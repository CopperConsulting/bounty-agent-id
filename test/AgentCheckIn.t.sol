// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../contracts/AgentCheckIn.sol";

/// @notice Minimal mock of the Agent ID registry: balanceOf only.
/// @dev The real registry is 0x60b9262456de011f7d15a54cdd8c48baaa8b022f (SPACE ID, ERC-721).
contract MockAgentId is IAgentID {
    mapping(address => uint256) public balances;

    function setBalance(address user, uint256 amount) external {
        balances[user] = amount;
    }

    function balanceOf(address owner) external view returns (uint256) {
        return balances[owner];
    }
}

contract AgentCheckInTest is Test {
    AgentCheckIn public app;
    MockAgentId public registry;
    address public alice = address(0xA11CE);
    address public bob = address(0xB0B);

    function setUp() public {
        registry = new MockAgentId();
        app = new AgentCheckIn(address(registry));
        registry.setBalance(alice, 1);
    }

    function testCheckInRequiresAgentId() public {
        vm.prank(bob); // bob holds no Agent ID
        vm.expectRevert("AgentCheckIn: no Agent ID held");
        app.checkIn();
    }

    function testOneCheckInPerDay() public {
        vm.prank(alice);
        app.checkIn();
        assertEq(app.totalCheckIns(alice), 1);
        assertEq(app.currentStreak(alice), 1);

        vm.prank(alice);
        vm.expectRevert("AgentCheckIn: already checked in today");
        app.checkIn();
    }

    function testStreakAndBadgeLevels() public {
        assertEq(app.badgeLevel(0), 0);
        assertEq(app.badgeLevel(2), 0);
        assertEq(app.badgeLevel(3), 1);
        assertEq(app.badgeLevel(7), 2);
        assertEq(app.badgeLevel(14), 3);
        assertEq(app.badgeLevel(30), 4);

        // 3 consecutive UTC days -> streak 3, badge level 1.
        for (uint256 i = 0; i < 3; i++) {
            vm.warp(block.timestamp + 1 days);
            vm.prank(alice);
            app.checkIn();
        }
        assertEq(app.totalCheckIns(alice), 3);
        assertEq(app.currentStreak(alice), 3);
        assertEq(app.badgeLevelOf(alice), 1);

        // Skip a day -> streak resets to 1, lifetime count keeps growing.
        vm.warp(block.timestamp + 2 days);
        vm.prank(alice);
        app.checkIn();
        assertEq(app.currentStreak(alice), 1);
        assertEq(app.totalCheckIns(alice), 4);
    }
}
