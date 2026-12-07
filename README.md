# AgentCheckIn — daily check-in for Agent ID holders

**Hackathon:** Binance Wallet × BNB Chain Agent ID Hackathon — 60,000 USDC total.
**Submission period:** Nov 18, 2026 08:00 UTC → **Dec 9, 2026 08:00 UTC (Dec 9, 02:00 CST)**.
**Status:** MVP scaffold. Contract written, not yet tested on-chain, **not deployed, not submitted**. No contract address exists yet — do not invent one.

## What it is

A tiny daily check-in dApp. A wallet holding a Binance Agent ID (`name.ai`) taps **Check In** once per UTC day. That's it.

- One check-in per UTC day per wallet.
- Gas only. The contract holds **no funds**: no payable functions, no token approvals, no withdrawals, no owner/admin role.
- Soulbound milestone badges, derived from lifetime check-ins — not tokens, not transferable:
  - Level 1: 3 check-ins · Level 2: 7 · Level 3: 14 · Level 4: 30
- Streaks: consecutive UTC days only. Miss a day and the streak resets to 1; the lifetime count keeps growing.

Why this shape: the Pioneer track is ranked by real on-chain Agent ID interactions and transaction count, so a daily habit with a reason to return is the cheapest honest way to generate genuine interactions. No funds at stake means no incentive to game it with wash value, and no approval risk for users.

## How Agent ID is used

Agent ID is the on-chain name of an Agentic Wallet, in the form `name.ai`. It is issued as a non-transferable ERC-721 by SPACE ID on BNB Chain.

- **Official Agent ID registry:** `0x60b9262456de011f7d15a54cdd8c48baaa8b022f` (SPACE ID, ERC-721, symbol AI, non-transferable). That address is the *registry*, not this project's contract.
- **Gating:** `AgentCheckIn.checkIn()` requires `balanceOf(msg.sender) > 0` on that registry. No Agent ID, no check-in.
- **Frontend:** shows the caller's Agent ID status from the same `balanceOf` call, cross-checked directly against the registry, plus total check-ins, streak, best streak, and badge level.
- **Known limitation (honest):** this MVP does *not* resolve the `.ai` name itself on-chain. The registry is not guaranteed to expose an enumerable / name-lookup interface this contract can safely rely on, and a wrong lookup would brick check-ins. Name display is a follow-up, not a launch blocker.

## Red lines (from the hackathon rules)

- No QR-code logins on third-party sites.
- No transactions without user confirmation — check-in is a normal wallet-confirmed transaction.
- No silent asset transfers — the contract moves no assets at all.
- Contracts open-source, verified on BscScan, with clear owner permissions — this contract has **no owner**, so there are no owner permissions to abuse.
- No impersonating Binance. This is a Copper Consulting Agency project, not affiliated with Binance.
- Never collect seed phrases or private keys. Nothing in this repo asks for them. Anyone asking for them in connection with this project is a scammer.

## Repo layout

```
contracts/AgentCheckIn.sol   # the whole contract (see "Contract design" below)
test/AgentCheckIn.t.sol      # Foundry tests (mock Agent ID registry)
frontend/index.html          # minimal UI, no build step
frontend/app.js              # ethers v6, wallet connect + check-in
foundry.toml                 # Foundry config (src = contracts)
PLAN.md                      # Dec 7–9 hour-by-hour sprint
```

## Contract design

`contracts/AgentCheckIn.sol`, Solidity `^0.8.24`, no external dependencies.

| Piece | Detail |
|---|---|
| `agentId` | Immutable address of the official Agent ID registry, set in the constructor. Mainnet: `0x60b9262456de011f7d15a54cdd8c48baaa8b022f` |
| `checkIn()` | Requires Agent ID held; requires not already checked in today (UTC day = `block.timestamp / 1 days`); updates streak, lifetime count, emits `CheckIn` |
| `badgeLevel(uint256)` | Pure: 0 / 3→1 / 7→2 / 14→3 / 30→4 |
| `badgeLevelOf(address)`, `hasCheckedInToday(address)`, `hasAgentId(address)` | Read-only views for the frontend |
| `totalCheckIns`, `currentStreak`, `bestStreak`, `lastCheckInDay` | Public mappings |
| `CheckIn(user, day, totalCheckIns, streak, badgeLevel)` | Event — this is the on-chain interaction the Pioneer track counts |

No `payable`, no `transfer`/`transferFrom`, no `approve`, no `selfdestruct`, no upgrade proxy.

## Run locally

Frontend only (no contract needed to look at the UI):

```bash
cd frontend
python3 -m http.server 8000
# open http://localhost:8000 — Check In stays disabled until CONTRACT_ADDRESS is set in app.js
```

Tests (requires [Foundry](https://book.getfoundry.sh/getting-started/installation)):

```bash
forge install foundry-rs/forge-std --no-commit
forge test
```

Expected: 3 tests pass — check-in requires an Agent ID, one check-in per day, streak + badge levels (including streak reset after a missed day).

> **Verified so far:** the contract compiled cleanly with `solc 0.8.24` on Dec 6, 2026, and `frontend/app.js` passed `node --check`. The Foundry tests have **not** been run yet (no `forge` installed in this environment) — run `forge test` before deploying. Do not deploy an untested contract.

## Deploy + verify on BscScan

Do this in order. Do **not** deploy to mainnet until the testnet version works end-to-end.

1. **Testnet first — BNB Smart Chain Testnet (chain 97).**
   - Get testnet BNB from the official BNB Chain testnet faucet.
   - Deploy `AgentCheckIn` with constructor arg `0x60b9262456de011f7d15a54cdd8c48baaa8b022f` (the same Agent ID registry exists on testnet — verify this on BscScan testnet before deploying; if the registry address differs there, use the testnet one and record it here).
   - In `frontend/app.js`, temporarily set `BNB_CHAIN_ID = 97` and `CONTRACT_ADDRESS` to the testnet address. Connect a wallet holding a *testnet* Agent ID, check in, confirm the streak/badge update, then check in again the same day and confirm it reverts.
2. **Mainnet — BNB Smart Chain (chain 56).**
   - Deploy with the same constructor arg. Keep the deployer key offline / in a hardware wallet; never paste a private key into chat, a file, or a form.
   - Record the deployed address here and in `frontend/app.js` (`CONTRACT_ADDRESS`, `BNB_CHAIN_ID = 56`). Do not claim a mainnet address before it exists.
3. **Verify on BscScan** (required — contracts must be verified and open-source).
   - BscScan → contract page → Verify & Publish → Solidity `0.8.24`, MIT licence, same source as `contracts/AgentCheckIn.sol`, constructor arg ABI-encoded.
   - Or `forge verify-contract <address> contracts/AgentCheckIn.sol:AgentCheckIn --chain 56 --etherscan-api-key <key> --constructor-args <encoded>`.
   - Confirm the BscScan page shows the source, the `agentId` registry address, and no hidden owner functions.
4. **Smoke-test mainnet** with a real Agent ID wallet: one check-in, confirm the event on BscScan, confirm the frontend reads it.

## Submission checklist

- [ ] `forge test` passes
- [ ] Testnet deploy + end-to-end check-in works
- [ ] Mainnet deploy on BNB Chain (chain 56)
- [ ] Contract verified + open-source on BscScan
- [ ] Frontend deployed / hosted with the real contract address, wallet connect works
- [ ] **At least 30 distinct Agent ID addresses have interacted with the contract during the submission period** (Nov 18 – Dec 9, 08:00 UTC) — see blocker below
- [ ] Submission filed via the **official Binance announcement** — re-check the announcement page for the submission link/form on the day you submit. Do **not** use a submission link from a DM, an X reply, or any third party. The official announcement is at `binance.com/en/support/announcement/detail/95f5dbe0ea674a48a739b59e046648bf`.
- [ ] Submission includes: project name, contract address + BscScan link, frontend link, GitHub repo link, and a short description of how Agent ID is used

**Prizes (per track, two tracks of $29,000 each — Ecosystem Pioneer and Application Innovation):** 1st $10,000 · 2nd $6,000 · 3rd $4,000 · 4th $3,000 · 5th $2,000 · 6th–10th $800 each.

## The honest blocker: 30 Agent ID interactions

Eligibility requires **at least 30 Agent ID addresses interacting with the contract during the submission period**. That is the whole ballgame, and it is the biggest risk — the contract can be perfect and still be ineligible with 29 users.

Deadline is Dec 9, 02:00 CST — about 2 days from Dec 7. A check-in takes one transaction per person per day, so every holder we reach needs to actually connect and click, not just see a post.

**Outreach plan (Derek-led — do not contact anyone without Derek's approval):**

1. **Dec 7, first:** deploy to testnet, then mainnet, verify, and get *one* real check-in working. Do not promote a broken link.
2. **Direct asks first (highest conversion):** Derek's own contacts who already hold an Agent ID — DM each one personally with the frontend link and one sentence: "one free check-in a day, gas only, no funds, helps my hackathon entry." Ask each to check in today and tomorrow.
3. **Public posts (Binance / BNB community):** one short post on X + Binance Square about the project, linking the frontend and the BscScan contract, with the honest pitch (daily check-in, badges at 3/7/14/30). No paid promotion, no fake claims, no "guaranteed prize" language.
4. **Agent / builder communities:** post in the BNB Chain / Agent ID builder channels Derek already uses, and in the hackathon's own community spaces if they exist. Offer to check in on *their* Agent ID projects in return.
5. **Track it:** count distinct Agent ID addresses from the `CheckIn` events on BscScan (not clicks, not sign-ups). Target: 10 by end of Dec 7, 20 by end of Dec 8, 30+ before 02:00 CST Dec 9. If we are below 20 on Dec 8, pivot all remaining time to outreach — no more features.
6. **Do not** buy interactions, pay people to check in, use bots, or check in from wallets Derek controls that do not genuinely hold Agent IDs. That would be fake usage and risks disqualification.

If we cannot reach 30, submit anyway if the work is done (the Innovation track is panel-judged), but be honest in the submission about the interaction count — do not inflate it.
