// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice Test and testnet stand-in for $EXTRA (1B supply, anyone can mint on testnet).
contract MockExtra is ERC20 {
    constructor() ERC20("EXTRA test", "tEXTRA") {
        _mint(msg.sender, 1_000_000_000 ether);
    }

    function faucet(uint256 amount) external {
        require(amount <= 10_000_000 ether, "max 10M");
        _mint(msg.sender, amount);
    }
}
