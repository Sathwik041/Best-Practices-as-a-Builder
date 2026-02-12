// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title DoSVulnerable
 * @dev Vulnerable to DoS via gas limit if the array grows too large.
 */
contract DoSVulnerable {
    address[] public investors;
    mapping(address => uint256) public investments;

    function invest() public payable {
        if (investments[msg.sender] == 0) {
            investors.push(msg.sender);
        }
        investments[msg.sender] += msg.value;
    }

    /**
     * @dev VULNERABILITY: If investors array is large, this will exceed gas limit.
     * Also, a single failing transfer will revert the whole loop.
     */
    function refundAll() public {
        for (uint256 i = 0; i < investors.length; i++) {
            address investor = investors[i];
            uint256 amount = investments[investor];
            if (amount > 0) {
                investments[investor] = 0;
                (bool success, ) = investor.call{value: amount}("");
                require(success, "Refund failed");
            }
        }
    }
}

/**
 * @title DoSFixed
 * @dev Uses the Pull-over-Push pattern to avoid DoS.
 */
contract DoSFixed {
    mapping(address => uint256) public credits;

    function invest() public payable {
        credits[msg.sender] += msg.value;
    }

    /**
     * @dev Instead of pushing funds, users must pull them.
     * This isolates failure and gas costs to the individual user.
     */
    function withdrawRefund() public {
        uint256 amount = credits[msg.sender];
        require(amount > 0, "Nothing to withdraw");

        credits[msg.sender] = 0;
        (bool success, ) = msg.sender.call{value: amount}("");
        require(success, "Withdrawal failed");
    }
}
