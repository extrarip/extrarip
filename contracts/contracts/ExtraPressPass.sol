// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title EXTRA! Press Pass
/// @notice Lock $EXTRA for 30, 90 or 180 days. The amount locked here is your reader tier on the site
///         (Subscriber, Press pass) and your vote weight at the Editor's desk. Locked tokens earn a share of
///         every ad sold in the paper: the ad contract sends half of each payment here, pro rata to the lock.
///         Leaving before the unlock date costs a fee that falls in a straight line from 10% to 0: half is
///         burned, half goes to the readers who stayed.
/// @dev No owner, no admin, no upgrade path. Nobody but the depositor can move a position.
contract ExtraPressPass is ReentrancyGuard {
    using SafeERC20 for IERC20;

    address public constant DEAD = 0x000000000000000000000000000000000000dEaD;
    uint256 public constant MAX_EARLY_FEE_BPS = 1000; // 10%
    uint256 private constant ACC = 1e18;

    IERC20 public immutable token;

    struct Position {
        uint256 amount;
        uint64 start; // when the current fee schedule began
        uint64 unlockAt; // fee is zero from this moment
        uint64 lastLockAt; // last deposit; the site counts votes only from locks made before the day began
    }

    mapping(address => Position) private _positions;
    mapping(address => uint256) private _rewardDebt;
    mapping(address => uint256) private _owed;
    uint256 public totalLocked;
    uint256 public accRewardPerToken;
    uint256 public totalRewards;
    uint256 public totalBurned;

    event Locked(address indexed user, uint256 amount, uint256 termDays, uint256 unlockAt);
    event Withdrawn(address indexed user, uint256 amount, uint256 fee, uint256 rewards);
    event Claimed(address indexed user, uint256 rewards);
    event RewardAdded(address indexed from, uint256 amount);
    event Burned(uint256 amount);

    error BadTerm();
    error ZeroAmount();
    error NothingLocked();

    constructor(IERC20 token_) {
        token = token_;
    }

    // ---------------------------------------------------------------- views

    function lockedOf(address user) external view returns (uint256) {
        return _positions[user].amount;
    }

    function pendingRewards(address user) public view returns (uint256) {
        Position storage p = _positions[user];
        return _owed[user] + (p.amount * accRewardPerToken) / ACC - _rewardDebt[user];
    }

    /// @notice The early-exit fee in basis points if `user` withdrew right now.
    function earlyFeeBps(address user) public view returns (uint256) {
        Position storage p = _positions[user];
        if (p.amount == 0 || block.timestamp >= p.unlockAt) return 0;
        return (MAX_EARLY_FEE_BPS * (p.unlockAt - block.timestamp)) / (p.unlockAt - p.start);
    }

    function positionOf(address user)
        external
        view
        returns (uint256 amount, uint256 start, uint256 unlockAt, uint256 lastLockAt, uint256 pending, uint256 feeBps)
    {
        Position storage p = _positions[user];
        return (p.amount, p.start, p.unlockAt, p.lastLockAt, pendingRewards(user), earlyFeeBps(user));
    }

    // ---------------------------------------------------------------- actions

    /// @notice Lock `amount` for `termDays` (30, 90 or 180). Adding to a position keeps the later unlock date;
    ///         if the new term ends later, the fee schedule restarts from now.
    function lock(uint256 amount, uint256 termDays) external nonReentrant {
        if (termDays != 30 && termDays != 90 && termDays != 180) revert BadTerm();
        if (amount == 0) revert ZeroAmount();
        _settle(msg.sender);

        uint256 before = token.balanceOf(address(this));
        token.safeTransferFrom(msg.sender, address(this), amount);
        uint256 received = token.balanceOf(address(this)) - before;
        if (received == 0) revert ZeroAmount();

        Position storage p = _positions[msg.sender];
        uint64 nowTs = uint64(block.timestamp);
        uint64 unlock = nowTs + uint64(termDays * 1 days);
        if (unlock > p.unlockAt) {
            p.start = nowTs;
            p.unlockAt = unlock;
        }
        p.lastLockAt = nowTs;
        p.amount += received;
        totalLocked += received;
        _rewardDebt[msg.sender] = (p.amount * accRewardPerToken) / ACC;
        emit Locked(msg.sender, received, termDays, p.unlockAt);
    }

    /// @notice Take everything out: principal minus any early-exit fee, plus unclaimed rewards.
    function withdraw() external nonReentrant {
        Position memory p = _positions[msg.sender];
        if (p.amount == 0) revert NothingLocked();
        uint256 fee = (p.amount * earlyFeeBps(msg.sender)) / 10_000;
        _settle(msg.sender);
        uint256 rewards = _owed[msg.sender];

        delete _positions[msg.sender];
        _owed[msg.sender] = 0;
        _rewardDebt[msg.sender] = 0;
        totalLocked -= p.amount;

        if (fee > 0) {
            uint256 burn = fee / 2;
            _burn(burn);
            _distribute(fee - burn); // to the readers who stayed (burned if nobody did)
        }
        token.safeTransfer(msg.sender, p.amount - fee + rewards);
        emit Withdrawn(msg.sender, p.amount, fee, rewards);
    }

    function claim() external nonReentrant {
        _settle(msg.sender);
        uint256 r = _owed[msg.sender];
        if (r == 0) revert ZeroAmount();
        _owed[msg.sender] = 0;
        token.safeTransfer(msg.sender, r);
        emit Claimed(msg.sender, r);
    }

    /// @notice Pay tokens to everyone with a lock, pro rata. Called by the ad contract; open to anyone.
    function notifyReward(uint256 amount) external nonReentrant {
        if (amount == 0) revert ZeroAmount();
        uint256 before = token.balanceOf(address(this));
        token.safeTransferFrom(msg.sender, address(this), amount);
        uint256 received = token.balanceOf(address(this)) - before;
        emit RewardAdded(msg.sender, received);
        _distribute(received);
    }

    // ---------------------------------------------------------------- internals

    function _settle(address user) private {
        uint256 amt = _positions[user].amount;
        uint256 accrued = (amt * accRewardPerToken) / ACC;
        _owed[user] += accrued - _rewardDebt[user];
        _rewardDebt[user] = accrued;
    }

    function _distribute(uint256 amount) private {
        if (amount == 0) return;
        if (totalLocked == 0) return _burn(amount);
        accRewardPerToken += (amount * ACC) / totalLocked;
        totalRewards += amount;
    }

    function _burn(uint256 amount) private {
        if (amount == 0) return;
        totalBurned += amount;
        token.safeTransfer(DEAD, amount);
        emit Burned(amount);
    }
}
