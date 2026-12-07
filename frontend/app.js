// AgentCheckIn frontend — vanilla JS + ethers v6, no build step.
// SECURITY: this page never asks for a seed phrase or private key.
// Check-in is a user-confirmed on-chain transaction only.

// --- CONFIG: fill these in after deployment (see README.md) ---
// BNB Smart Chain mainnet contract address, once deployed + verified on BscScan.
// Leave as the zero address until then; the UI will say "not deployed yet".
const CONTRACT_ADDRESS = "0x0000000000000000000000000000000000000000";
// Official Agent ID registry (SPACE ID, ERC-721, non-transferable), BNB Chain.
const AGENT_ID_CONTRACT = "0x60b9262456de011f7d15a54cdd8c48baaa8b022f";
const BNB_CHAIN_ID = 56; // BNB Smart Chain mainnet. Testnet (97) for testing — see README.md.

const ABI = [
  "function checkIn() external",
  "function hasAgentId(address) external view returns (bool)",
  "function hasCheckedInToday(address) external view returns (bool)",
  "function totalCheckIns(address) external view returns (uint256)",
  "function currentStreak(address) external view returns (uint256)",
  "function bestStreak(address) external view returns (uint256)",
  "function badgeLevelOf(address) external view returns (uint256)",
  "function agentId() external view returns (address)",
];
const AGENT_ID_ABI = ["function balanceOf(address) external view returns (uint256)"];

const BADGE_NAMES = ["No badge yet", "Level 1 — 3 check-ins", "Level 2 — 7 check-ins", "Level 3 — 14 check-ins", "Level 4 — 30 check-ins"];

let provider, signer, contract, account;

const $ = (id) => document.getElementById(id);
const setStatus = (msg) => { $("status").textContent = msg; };

async function refresh() {
  if (!contract || !account) return;
  try {
    const [hasId, checkedIn, total, streak, best, badge] = await Promise.all([
      contract.hasAgentId(account),
      contract.hasCheckedInToday(account),
      contract.totalCheckIns(account),
      contract.currentStreak(account),
      contract.bestStreak(account),
      contract.badgeLevelOf(account),
    ]);
    // Cross-check the Agent ID balance directly against the official registry.
    const registry = new ethers.Contract(AGENT_ID_CONTRACT, AGENT_ID_ABI, provider);
    const balance = await registry.balanceOf(account);

    $("agentId").textContent =
      `Agent ID: ${hasId ? "held" : "not held"} (${balance.toString()} token(s) on the official registry)`;
    $("stats").textContent =
      `Lifetime check-ins: ${total} | Current streak: ${streak} day(s) | Best streak: ${best} | Checked in today: ${checkedIn ? "yes" : "no"}`;
    $("badge").textContent = `Badge: ${BADGE_NAMES[Number(badge)] || "—"}`;
    $("checkInBtn").disabled = !hasId || checkedIn;
    if (!hasId) setStatus("This wallet does not hold an Agent ID (name.ai). Get one in the Binance app first — Wallet → Agent ID.");
    else if (checkedIn) setStatus("Already checked in today (UTC). Come back tomorrow.");
    else setStatus("Ready — tap Check In and confirm the transaction in your wallet.");
  } catch (e) {
    setStatus("Could not read contract state: " + (e?.message || e));
  }
}

$("connectBtn").addEventListener("click", async () => {
  if (!window.ethereum) { setStatus("No wallet found. Install / open a wallet that supports BNB Chain (e.g. Binance Wallet) and reload."); return; }
  try {
    provider = new ethers.BrowserProvider(window.ethereum);
    const network = await provider.getNetwork();
    if (Number(network.chainId) !== BNB_CHAIN_ID) {
      setStatus(`Wrong network: connected to chain ${network.chainId}, this dApp uses BNB Smart Chain (${BNB_CHAIN_ID}). Switch networks in your wallet and reconnect.`);
      return;
    }
    if (CONTRACT_ADDRESS === "0x0000000000000000000000000000000000000000") {
      setStatus("Contract not deployed yet — CONTRACT_ADDRESS in frontend/app.js is still the zero address. See README.md for deploy steps.");
      return;
    }
    const accounts = await provider.send("eth_requestAccounts", []);
    account = accounts[0];
    signer = await provider.getSigner();
    contract = new ethers.Contract(CONTRACT_ADDRESS, ABI, signer);
    $("wallet").textContent = `Connected: ${account}`;
    await refresh();
  } catch (e) {
    setStatus("Connection failed: " + (e?.message || e));
  }
});

$("checkInBtn").addEventListener("click", async () => {
  if (!contract) return;
  $("checkInBtn").disabled = true;
  setStatus("Waiting for you to confirm the transaction in your wallet…");
  try {
    const tx = await contract.checkIn(); // user-confirmed; nothing is sent silently
    setStatus(`Transaction sent: ${tx.hash} — waiting for confirmation…`);
    await tx.wait();
    setStatus("Checked in! 🎉");
    await refresh();
  } catch (e) {
    setStatus("Check-in failed or was rejected in your wallet: " + (e?.message || e));
    await refresh();
  }
});
