// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title AgentCheckIn — daily check-in for Binance Agent ID holders
/// @notice MVP for the Binance Wallet x BNB Chain Agent ID Hackathon.
/// @dev
///  - One check-in per UTC day per wallet. Gas only. No funds are held:
///    the contract has no payable functions, no token approvals, no
///    withdrawals, and no owner / admin role at all.
///  - An Agent ID is the on-chain name of an Agentic Wallet (`name.ai`),
///    issued as a non-transferable ERC-721 by SPACE ID on BNB Chain:
///    0x60b9262456de011f7d15a54cdd8c48baaa8b022f
///    (see README.md — that address is the *official Agent ID registry*,
///    not this project's contract).
///  - Gating is deliberately minimal: a caller must hold >= 1 Agent ID
///    token (`balanceOf(msg.sender) > 0`). We do NOT try to resolve the
///    `.ai` name on-chain in this MVP — the registry is not guaranteed
///    to expose an enumerable / name-lookup interface this contract can
///    rely on, and a wrong lookup would brick check-ins. The frontend
///    shows the caller's Agent ID status from the same `balanceOf` call
///    and the README records this as a known limitation / follow-up.
///  - Milestone "badges" are soulbound by construction: they are derived
///    from a wallet's own lifetime check-in count, are not tokens, cannot
///    be transferred, and are never minted to anyone else. `badgeLevel`
///    returns 0-4 (0 = none, 1 = 3 check-ins, 2 = 7, 3 = 14, 4 = 30).
///  - Every check-in is a user-confirmed transaction. The contract never
///    moves assets, never calls another contract on the user's behalf
///    except the read-only `balanceOf` check above, and never collects
///    seed phrases or private keys (nothing in this repo asks for them).
interface IAgentID {
    function balanceOf(address owner) external view returns (uint256);
}

contract AgentCheckIn {
    /// @notice Official Agent ID registry on BNB Smart Chain (SPACE ID, ERC-721, non-transferable).
    IAgentID public immutable agentId;

    /// @notice UTC day of the caller's most recent check-in (block.timestamp / 1 days).
    mapping(address => uint256) public lastCheckInDay;

    /// @notice Lifetime check-ins per wallet.
    mapping(address => uint256) public totalCheckIns;

    /// @notice Current consecutive-day streak per wallet.
    mapping(address => uint256) public currentStreak;

    /// @notice Best streak ever achieved per wallet.
    mapping(address => uint256) public bestStreak;

    event CheckIn(
        address indexed user,
        uint256 indexed day,
        uint256 totalCheckIns,
        uint256 streak,
        uint256 badgeLevel
    );

    /// @param _agentId Official Agent ID registry address.
    ///  Mainnet: 0x60b9262456de011f7d15a54cdd8c48baaa8b022f
    constructor(address _agentId) {
        require(_agentId != address(0), "AgentCheckIn: zero Agent ID address");
        agentId = IAgentID(_agentId);
    }

    /// @notice Milestone badge level for a lifetime check-in count.
    /// @dev Pure function so the frontend and judges can verify it off-chain too.
    function badgeLevel(uint256 _totalCheckIns) public pure returns (uint256) {
        if (_totalCheckIns >= 30) return 4;
        if (_totalCheckIns >= 14) return 3;
        if (_totalCheckIns >= 7) return 2;
        if (_totalCheckIns >= 3) return 1;
        return 0;
    }

    /// @notice Badge level for a specific wallet.
    function badgeLevelOf(address _user) external view returns (uint256) {
        return badgeLevel(totalCheckIns[_user]);
    }

    /// @notice Whether a wallet has already checked in today (UTC).
    function hasCheckedInToday(address _user) external view returns (bool) {
        return lastCheckInDay[_user] == block.timestamp / 1 days;
    }

    /// @notice Whether a wallet holds at least one Agent ID.
    function hasAgentId(address _user) external view returns (bool) {
        return agentId.balanceOf(_user) > 0;
    }

    /// @notice Check in for today. One per UTC day. Caller must hold an Agent ID.
    /// @dev Gas only. Reverts if the caller has no Agent ID or already checked in today.
    function checkIn() external {
        require(agentId.balanceOf(msg.sender) > 0, "AgentCheckIn: no Agent ID held");

        uint256 day = block.timestamp / 1 days;
        require(lastCheckInDay[msg.sender] != day, "AgentCheckIn: already checked in today");

        // Streak: consecutive UTC days only. A missed day resets to 1.
        if (lastCheckInDay[msg.sender] == day - 1) {
            currentStreak[msg.sender] += 1;
        } else {
            currentStreak[msg.sender] = 1;
        }
        if (currentStreak[msg.sender] > bestStreak[msg.sender]) {
            bestStreak[msg.sender] = currentStreak[msg.sender];
        }

        lastCheckInDay[msg.sender] = day;
        totalCheckIns[msg.sender] += 1;

        emit CheckIn(
            msg.sender,
            day,
            totalCheckIns[msg.sender],
            currentStreak[msg.sender],
            badgeLevel(totalCheckIns[msg.sender])
        );
    }
}
