// SPDX-License-Identifier: AGPL-3.0
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../contracts/RevenueSplitter.sol";

contract RevenueSplitterTest is Test {
    RevenueSplitter s;
    address founder = makeAddr("founder");
    address treasury = makeAddr("treasury");
    address guardian = makeAddr("guardian");
    address payer = makeAddr("payer");

    function setUp() public {
        s = new RevenueSplitter(founder, treasury, guardian);
        vm.deal(payer, 1000 ether);
    }

    function pay(uint256 amount) internal {
        vm.prank(payer);
        (bool ok, ) = address(s).call{value: amount}("");
        require(ok, "payment failed");
    }

    function test_Split10_90() public {
        pay(1 ether);
        assertEq(s.owed(founder), 0.1 ether);
        assertEq(s.owed(treasury), 0.9 ether);
    }

    function test_RoundingGoesToCommunity() public {
        pay(9 wei); // 10 % de 9 = 0,9 -> 0
        assertEq(s.owed(founder), 0);
        assertEq(s.owed(treasury), 9);
    }

    function testFuzz_NothingLost(uint96 amount) public {
        vm.deal(payer, amount);
        pay(amount);
        assertEq(s.owed(founder) + s.owed(treasury), amount);
        assertLe(s.owed(founder), uint256(amount) / 10);
    }

    function test_Withdraw() public {
        pay(1 ether);
        vm.prank(founder);
        s.withdraw();
        assertEq(founder.balance, 0.1 ether);
        assertEq(s.owed(founder), 0);
        vm.prank(treasury);
        s.withdraw();
        assertEq(treasury.balance, 0.9 ether);
        assertEq(address(s).balance, 0);
    }

    function test_NoDoubleWithdraw() public {
        pay(1 ether);
        vm.startPrank(founder);
        s.withdraw();
        s.withdraw();
        vm.stopPrank();
        assertEq(founder.balance, 0.1 ether);
    }

    function test_StrangerGetsNothing() public {
        pay(1 ether);
        address stranger = makeAddr("stranger");
        vm.prank(stranger);
        s.withdraw();
        assertEq(stranger.balance, 0);
        assertEq(address(s).balance, 1 ether);
    }

    function test_OnlyGuardianCanPause() public {
        vm.prank(founder);
        vm.expectRevert("not guardian");
        s.setPaused(true);
    }

    function test_PauseBlocksPaymentsButNotWithdrawals() public {
        pay(1 ether);
        vm.prank(guardian);
        s.setPaused(true);
        vm.prank(payer);
        (bool ok, ) = address(s).call{value: 1 ether}("");
        assertFalse(ok);
        vm.prank(treasury);
        s.withdraw();
        assertEq(treasury.balance, 0.9 ether);
    }
}
