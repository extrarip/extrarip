// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @dev Test only: a token that can refuse transfers to one address.
contract BlockingToken is ERC20 {
    address public blocked;
    constructor() ERC20("Blocking", "BLK") {}
    function mint(address to, uint256 a) external { _mint(to, a); }
    function block(address a) external { blocked = a; }
    function _update(address from, address to, uint256 v) internal override {
        require(to != blocked || to == address(0), "blocked");
        super._update(from, to, v);
    }
}
