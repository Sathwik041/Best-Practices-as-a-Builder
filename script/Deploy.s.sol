// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/Security/Reentrancy.sol";
import "../src/Optimization/GasSavingPatterns.sol";

contract DeployBestPractices is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envOr("PRIVATE_KEY", uint256(0));
        
        if (deployerPrivateKey != 0) {
            vm.startBroadcast(deployerPrivateKey);
        } else {
            vm.startBroadcast();
        }

        new ReentrancySecured();
        new GasOptimization();

        vm.stopBroadcast();
    }
}
