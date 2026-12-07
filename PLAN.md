# PLAN.md — Agent ID Hackathon sprint, Dec 7–9, 2026

**Deadline: Dec 9, 2026 08:00 UTC = 02:00 CST.** Submission window closes then; internal review runs Dec 9–17, public review Dec 17–20.
**Goal:** a live, verified, submitted daily check-in dApp with 30+ Agent ID holders interacting.
**Rule for the whole sprint:** ship the smallest thing that works, then spend the remaining time on the 30-interaction blocker. No new features after Dec 8 morning.

## Dec 7 (Sun) — build + testnet

| Time (CST) | Work | Done when |
|---|---|---|
| Morning | Scaffold is in the repo (this commit): contract, frontend, tests, README | Files pushed to `CopperConsulting/bounty-agent-id` |
| Midday | Install Foundry, run `forge test` — fix any compile/test failures | All 3 tests pass |
| Afternoon | Deploy to BSC Testnet (chain 97), verify on testnet BscScan | Testnet contract address recorded in README |
| Afternoon | End-to-end test: connect a testnet Agent ID wallet, check in, confirm streak/badge, confirm same-day re-check-in reverts | One real testnet `CheckIn` event visible |
| Evening | Deploy to **mainnet** (chain 56), verify on BscScan, set `CONTRACT_ADDRESS` in `frontend/app.js`, host the frontend | Mainnet address + BscScan link recorded; frontend works with a real Agent ID wallet |
| Evening | One real mainnet check-in from Derek's wallet | First mainnet `CheckIn` event on BscScan |

**Stop condition:** if testnet does not work by evening, do not deploy mainnet blind. Fix testnet first.

## Dec 8 (Mon) — outreach, day 1

| Time (CST) | Work | Done when |
|---|---|---|
| Morning | Confirm mainnet contract + frontend still work; write the one-sentence pitch + post | Post live on X / Binance Square |
| Morning–afternoon | **Outreach sprint:** personal DMs to every Agent ID holder Derek knows; post in BNB / Agent ID builder channels | 10 distinct Agent ID check-ins on-chain |
| Afternoon | Check the count from `CheckIn` events on BscScan (not clicks) | Count written down; if < 10, keep DMing — no coding |
| Evening | Second round of asks to anyone who saw the post but hasn't checked in; ask early users to bring one friend | 20 distinct Agent ID check-ins on-chain |

**No new features today.** Only bug fixes that block a check-in.

## Dec 9 (Tue) — submit before 02:00 CST

| Time (CST) | Work | Done when |
|---|---|---|
| 00:00–01:00 | Final outreach push; count distinct Agent ID addresses from BscScan events | Best-effort count, honestly recorded |
| 01:00–01:30 | **Submit** via the official Binance announcement link/form (re-check the announcement page that morning — do not use a link from a DM or X reply). Include contract + BscScan link, frontend link, repo link, Agent ID description | Submission confirmation saved (screenshot / confirmation text) |
| 01:30–02:00 | Buffer: fix anything the submission form rejects; confirm the entry is in | Submitted before 02:00 CST |

**After 02:00 CST the window is closed.** Do not keep building for this hackathon after that; log the result and move to the Base Stocks hackathon (due Dec 12).

## What "done" means

1. Contract deployed on BNB Chain mainnet, verified + open-source on BscScan.
2. Frontend live, wallet connect + check-in working for an Agent ID holder.
3. Submission filed before Dec 9, 02:00 CST.
4. 30+ distinct Agent ID addresses interacted — the eligibility threshold. Tracked from on-chain events only.

## Risks

- **30 interactions (biggest):** ~2 days is very short to recruit 30 real Agent ID holders. Mitigation: start outreach the moment mainnet works; personal DMs beat posts; ask early users to bring a friend.
- **Agent ID registry on testnet:** the testnet registry address may differ from mainnet. Verify on testnet BscScan before deploying there; do not assume.
- **Submission link:** the official announcement does not make the submission form obvious — re-check it on Dec 9 morning. If no form is findable, check @BinanceWallet / @BNBCHAIN official posts and do not trust third-party links.
- **Gas / wallet friction:** every check-in costs gas and a wallet confirmation. Keep the pitch honest about that; never offer to pay gas on someone's behalf without Derek's approval.
