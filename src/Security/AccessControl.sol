// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title AccessControlledContract
 * @dev Demonstrates secure access control using OpenZeppelin's Ownable.
 */
contract AccessControlledContract is Ownable {
    uint256 public data;

    // The constructor passes the initial owner to the Ownable constructor
    constructor(address initialOwner) Ownable(initialOwner) {}

    /**
     * @dev Only the owner can call this function.
     */
    function setData(uint256 _data) public onlyOwner {
        data = _data;
    }

    /**
     * @dev Anyone can call this function.
     */
    function getData() public view returns (uint256) {
        return data;
    }
}
