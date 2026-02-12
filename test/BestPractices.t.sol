// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/Security/Reentrancy.sol";
import "../src/Optimization/GasSavingPatterns.sol";
import "../src/Security/AccessControl.sol";
import "../src/Security/DoSPrevention.sol";

contract BestPracticesTest is Test {
    ReentrancySecured public secured;
    GasOptimization public optimizer;
    AccessControlledContract public accessControl;
    DoSFixed public dosFixed;

    address public owner = address(1);
    address public user = address(2);

    function setUp() public {
        secured = new ReentrancySecured();
        optimizer = new GasOptimization();
        accessControl = new AccessControlledContract(owner);
        dosFixed = new DoSFixed();
    }

    receive() external payable {}

    function testAccessControl() public {
        vm.prank(owner);
        accessControl.setData(42);
        assertEq(accessControl.getData(), 42);

        vm.prank(user);
        vm.expectRevert(); // Should fail as user is not owner
        accessControl.setData(100);
    }

    function testPullOverPush() public {
        vm.deal(user, 1 ether);
        vm.prank(user);
        dosFixed.invest{value: 1 ether}();
        
        assertEq(address(dosFixed).balance, 1 ether);

        vm.prank(user);
        dosFixed.withdrawRefund();
        assertEq(user.balance, 1 ether);
    }

    function testDepositWithdraw() public {
        secured.deposit{value: 1 ether}();
        assertEq(secured.balances(address(this)), 1 ether);
        
        secured.withdraw();
        assertEq(secured.balances(address(this)), 0);
    }

    function testGasEfficiency() public view {
        uint256[] memory data = new uint256[](100);
        for (uint256 i = 0; i < 100; i++) {
            data[i] = i;
        }

        uint256 gasBefore = gasleft();
        optimizer.unoptimizedSum(data);
        uint256 gasUsedUnoptimized = gasBefore - gasleft();

        gasBefore = gasleft();
        optimizer.optimizedSum(data);
        uint256 gasUsedOptimized = gasBefore - gasleft();

        console.log("Gas used (unoptimized):", gasUsedUnoptimized);
        console.log("Gas used (optimized):", gasUsedOptimized);
        
        // Assert that optimized version uses less gas
        assertTrue(gasUsedOptimized < gasUsedUnoptimized, "Optimization failed");
    }
}
