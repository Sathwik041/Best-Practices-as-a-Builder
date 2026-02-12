// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ReentrancyVulnerable
 * @dev This contract is vulnerable to reentrancy attacks.
 */
contract ReentrancyVulnerable {
    mapping(address => uint256) public balances;

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() public {
        uint256 bal = balances[msg.sender];
        require(bal > 0);

        (bool sent, ) = msg.sender.call{value: bal}("");
        require(sent, "Failed to send Ether");

        // VULNERABILITY: State is updated AFTER the external call
        balances[msg.sender] = 0;
    }
}

/**
 * @title ReentrancySecured
 * @dev This contract follows the Checks-Effects-Interactions pattern to prevent reentrancy.
 */
contract ReentrancySecured {
    mapping(address => uint256) public balances;

    function deposit() public payable {
        balances[msg.sender] += msg.value;
    }

    function withdraw() public {
        uint256 bal = balances[msg.sender];
        require(bal > 0, "Insufficient balance");

        // 1. CHECKS: (already done above)
        
        // 2. EFFECTS: Update state before interaction
        balances[msg.sender] = 0;

        // 3. INTERACTIONS: External call
        (bool sent, ) = msg.sender.call{value: bal}("");
        require(sent, "Failed to send Ether");
    }
}
