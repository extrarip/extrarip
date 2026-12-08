// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Ownable2Step, Ownable} from "@openzeppelin/contracts/access/Ownable2Step.sol";

interface IPressPass {
    function notifyReward(uint256 amount) external;
}

/// @title EXTRA! Front Page
/// @notice The paper's ad desk, on-chain.
///  1. The front-page banner for each day is sold by open auction in $EXTRA. Outbid bidders are refunded
///     in the same transaction. Bidding for a day closes 2 hours before it starts (UTC), which is the
///     editor's review window. The editor can only refuse an ad: the full bid goes back to the bidder.
///  2. Small ads (classifieds, boxed, society) are paid here at the price the editor quoted.
///  3. Every payment is split the same way: 50% burned, 50% to readers with a lock in the Press Pass.
///  4. Each day's edition is fingerprinted here once, so it can't be quietly rewritten later.
/// @dev The owner can change the editor, the publisher and the minimum bid. Nobody can withdraw funds:
///      the contract only refunds bidders, burns, and pays the Press Pass.
contract ExtraFrontPage is ReentrancyGuard, Ownable2Step {
    using SafeERC20 for IERC20;

    address public constant DEAD = 0x000000000000000000000000000000000000dEaD;
    uint256 public constant CLOSE_BEFORE = 2 hours;
    uint256 public constant MAX_DAYS_AHEAD = 7;
    uint256 public constant MIN_RAISE_BPS = 500; // a new bid must beat the leader by 5%
    uint256 public constant BURN_BPS = 5000;

    IERC20 public immutable token;
    IPressPass public immutable pressPass;

    address public editor;
    address public publisher;
    uint256 public minBid;

    struct Slot {
        address bidder;
        uint256 amount;
        bytes32 adHash; // keccak256 of the ad text; the text itself is kept by the site
        bool settled;
    }

    mapping(uint256 => Slot) public slots; // day number (unix time / 1 day) => banner auction
    mapping(bytes32 => bool) public adPaid; // small-ad id => paid
    mapping(uint256 => bytes32) public editions; // day number => edition fingerprint
    mapping(address => uint256) public refunds; // only used if a direct refund transfer failed

    uint256 public totalBurned;
    uint256 public totalToReaders;

    event Bid(uint256 indexed day, address indexed bidder, uint256 amount, bytes32 adHash, address prevBidder, uint256 prevAmount);
    event Rejected(uint256 indexed day, address indexed bidder, uint256 amount, bytes32 adHash);
    event Settled(uint256 indexed day, address indexed bidder, uint256 amount, uint256 burned, uint256 toReaders);
    event AdPaid(bytes32 indexed adId, address indexed payer, uint256 amount, uint256 burned, uint256 toReaders);
    event Published(uint256 indexed day, bytes32 fingerprint);
    event RefundQueued(address indexed to, uint256 amount);
    event EditorSet(address editor);
    event PublisherSet(address publisher);
    event MinBidSet(uint256 minBid);

    error NotEditor();
    error NotPublisher();
    error BadDay();
    error BiddingClosed();
    error BidTooLow(uint256 needed);
    error NoBid();
    error AlreadySettled();
    error NotStarted();
    error AlreadyPaid();
    error AlreadyPublished();
    error ZeroAmount();
    error FeeOnTransfer();

    constructor(IERC20 token_, IPressPass pressPass_, address editor_, uint256 minBid_) Ownable(msg.sender) {
        token = token_;
        pressPass = pressPass_;
        editor = editor_;
        publisher = editor_;
        minBid = minBid_;
        emit EditorSet(editor_);
        emit PublisherSet(editor_);
        emit MinBidSet(minBid_);
    }

    // ---------------------------------------------------------------- views

    function today() public view returns (uint256) {
        return block.timestamp / 1 days;
    }

    function closesAt(uint256 day) public pure returns (uint256) {
        return day * 1 days - CLOSE_BEFORE;
    }

    /// @notice The smallest bid that would take the lead for `day`.
    function nextMinBid(uint256 day) public view returns (uint256) {
        uint256 cur = slots[day].amount;
        if (cur == 0) return minBid;
        uint256 n = cur + (cur * MIN_RAISE_BPS) / 10_000;
        return n > cur ? n : cur + 1;
    }

    /// @notice Banner slots from `fromDay`, `count` days: bidder, amount, ad hash, settled.
    function slotsRange(uint256 fromDay, uint256 count) external view returns (Slot[] memory out) {
        out = new Slot[](count);
        for (uint256 i; i < count; i++) out[i] = slots[fromDay + i];
    }

    // ---------------------------------------------------------------- banner auction

    function bid(uint256 day, uint256 amount, bytes32 adHash) external nonReentrant {
        uint256 t = today();
        if (day <= t || day > t + MAX_DAYS_AHEAD) revert BadDay();
        if (block.timestamp >= closesAt(day)) revert BiddingClosed();
        uint256 need = nextMinBid(day);
        if (amount < need) revert BidTooLow(need);
        _pull(amount);

        Slot storage s = slots[day];
        (address prev, uint256 prevAmount) = (s.bidder, s.amount);
        s.bidder = msg.sender;
        s.amount = amount;
        s.adHash = adHash;
        if (prev != address(0)) _refund(prev, prevAmount);
        emit Bid(day, msg.sender, amount, adHash, prev, prevAmount);
    }

    /// @notice Editor refuses the leading ad for `day`. The bidder gets the full amount back and the slot reopens.
    function reject(uint256 day) external nonReentrant {
        if (msg.sender != editor) revert NotEditor();
        Slot storage s = slots[day];
        if (s.settled) revert AlreadySettled();
        if (s.bidder == address(0)) revert NoBid();
        (address who, uint256 amt, bytes32 h) = (s.bidder, s.amount, s.adHash);
        delete slots[day];
        _refund(who, amt);
        emit Rejected(day, who, amt, h);
    }

    /// @notice Once the day has started, anyone can settle its auction: half burned, half to Press Pass lockers.
    function settle(uint256 day) external nonReentrant {
        if (block.timestamp < day * 1 days) revert NotStarted();
        Slot storage s = slots[day];
        if (s.settled) revert AlreadySettled();
        if (s.amount == 0) revert NoBid();
        s.settled = true;
        (uint256 burned, uint256 toReaders) = _split(s.amount);
        emit Settled(day, s.bidder, s.amount, burned, toReaders);
    }

    // ---------------------------------------------------------------- small ads

    /// @notice Pay for an approved small ad. `adId` is keccak256("extra-ad:" + booking id) from the site.
    function payAd(bytes32 adId, uint256 amount) external nonReentrant {
        if (adPaid[adId]) revert AlreadyPaid();
        if (amount == 0) revert ZeroAmount();
        adPaid[adId] = true;
        _pull(amount);
        (uint256 burned, uint256 toReaders) = _split(amount);
        emit AdPaid(adId, msg.sender, amount, burned, toReaders);
    }

    // ---------------------------------------------------------------- edition ledger

    function publish(uint256 day, bytes32 fingerprint) external {
        if (msg.sender != publisher) revert NotPublisher();
        if (editions[day] != bytes32(0)) revert AlreadyPublished();
        if (fingerprint == bytes32(0) || day > today()) revert BadDay();
        editions[day] = fingerprint;
        emit Published(day, fingerprint);
    }

    // ---------------------------------------------------------------- refunds that could not be sent

    function claimRefund() external nonReentrant {
        uint256 r = refunds[msg.sender];
        if (r == 0) revert ZeroAmount();
        refunds[msg.sender] = 0;
        token.safeTransfer(msg.sender, r);
    }

    // ---------------------------------------------------------------- owner

    function setEditor(address e) external onlyOwner {
        editor = e;
        emit EditorSet(e);
    }

    function setPublisher(address p) external onlyOwner {
        publisher = p;
        emit PublisherSet(p);
    }

    function setMinBid(uint256 m) external onlyOwner {
        minBid = m;
        emit MinBidSet(m);
    }

    // ---------------------------------------------------------------- internals

    function _pull(uint256 amount) private {
        uint256 before = token.balanceOf(address(this));
        token.safeTransferFrom(msg.sender, address(this), amount);
        if (token.balanceOf(address(this)) - before != amount) revert FeeOnTransfer();
    }

    function _split(uint256 amount) private returns (uint256 burned, uint256 toReaders) {
        burned = (amount * BURN_BPS) / 10_000;
        toReaders = amount - burned;
        totalBurned += burned;
        totalToReaders += toReaders;
        token.safeTransfer(DEAD, burned);
        token.forceApprove(address(pressPass), toReaders);
        pressPass.notifyReward(toReaders);
    }

    // A refund that fails (e.g. a blocked address) is parked for claimRefund() instead of blocking the auction.
    function _refund(address to, uint256 amount) private {
        (bool ok, bytes memory data) = address(token).call(abi.encodeCall(IERC20.transfer, (to, amount)));
        if (!ok || (data.length != 0 && !abi.decode(data, (bool)))) {
            refunds[to] += amount;
            emit RefundQueued(to, amount);
        }
    }
}
