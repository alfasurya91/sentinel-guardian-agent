# Sentinel — deployment record

## BSC mainnet (chainId 56) — ✅ DEPLOYED 2026-12-01 ~00:00 WIB (Agent ID Hackathon)

- Deployer (same disposable key as testnet, in `.env.local`): `0x9858d01522CdfFADC6022fc20cDf68988e339a3D`
  Funded 0.0005 BNB from the user's Binance Agentic wallet (tx `0x374f3c4af9dc933385adcb4f387c8dde1bb5e70a4f64fc16968d98a1757c667a`, after the user added the deployer to his Binance address book).
- **SentinelRegistry: `0x641E21b0A53872f6D11534783cdA825C001bCa4a`** (same address as testnet — deployer nonce 0)
  Explorer: https://bscscan.com/address/0x641E21b0A53872f6D11534783cdA825C001bCa4a
- This build adds the **Agent ID gate**: `setPolicy` requires `balanceOf(msg.sender) > 0` on the Binance .ai Agent ID registry `0x60B9262456dE011F7d15a54CdD8c48bAaa8B022F` (verified on-chain before deploy; fork-simulated end-to-end; 12/12 forge tests pass).

| Step | Tx hash | Gas |
|---|---|---|
| Deploy SentinelRegistry | `0xbc59095b2be1d971929b71faa989719a394414f92339eb0ea653d4074e82fa4f` | 1,888,423 |
| `setOperator(deployer, true)` | `0xc7a2aeb01516362d18fbd2fad48aba212eb6d373a7f73166d20dec43669210a3` | 48,265 |
| `setPolicy(freeOnly=true, paused=false, maxValuePerTx=0, dailyTxCap=5)` — from the user's Agentic wallet `0x16c3a45B80A27F81e511D04610C7726a0aa2098c` (Agent ID holder) via baw contract-call | `0x5e8278b970544a4cb5c11af6fd63f7513ab38ccf6182dba6d82edf8b8dd2b201` | 78,639 |
| `logDecision(agentic wallet, Agent Ape Club, MINT, BLOCK, SIMULATION_FAILED)` — by deployer (operator) | `0x3a470d89fa7a1a2c54eeef9a15b18a50cf3937c83b4f90e9b5441f5af7e888c4` | 124,683 |

Read-back verified on-chain: decisionsCount = 1; getPolicy(agentic) = (exists, freeOnly=true, paused=false, 0, 5); hasAgentId(agentic) = true; evaluate(agentic, 0, true) = PASS/NONE. Balances after: deployer 0.000397 BNB, Agentic 0.000973 BNB.
Owner permissions: `owner` = deployer; only `setOperator` is owner-gated. Policy writes are per-wallet and Agent-ID-gated; the agent only reads policy and appends decisions (logger must be the wallet, its authorized logger, or an operator). No function moves funds or grants approvals.

## BSC testnet (chainId 97) — ✅ DEPLOYED 2026-11-10

- Disposable deployer (testnet-only, generated for this project):
  `0x9858d01522CdfFADC6022fc20cDf68988e339a3D`
  (private key lives only in `.env.local`, chmod 600, gitignored)
- Funded by the user via the official faucet 2026-11-10: **0.03 tBNB**
- **SentinelRegistry: `0x641E21b0A53872f6D11534783cdA825C001bCa4a`**
  Explorer: https://testnet.bscscan.com/address/0x641E21b0A53872f6D11534783cdA825C001bCa4a

| Step | Tx hash |
|---|---|
| Deploy SentinelRegistry | `0xcd1046316d13941b1c249ac49a1f9b735f4afa71b49a2db3319c7152472090eb` |
| `setOperator(deployer, true)` | `0xb24b51c033d2033dd9e57f1dcec1c65afd8c43e96ced93f9d5334ea4e33915bb` |
| `setPolicy(freeOnly=true, paused=false, maxValuePerTx=0, dailyTxCap=5)` | `0x43f35a175707e5c7d09c72d2443b83c8fc76ba6919ab5ed06054977a500f0c0c` |
| `logDecision(user wallet, Agent Ape Club, MINT, BLOCK, SIMULATION_FAILED)` | `0xd215bb2957fbdbbb86a0c38cbde6841d707953e43af83064078ecc999b2b9091` |

Read-back verified on-chain: decisionsCount = 1; getPolicy(deployer) = (exists, freeOnly=true, paused=false, 0, 5).
Tooling note: BSC testnet enforces a minimum priority fee (0.1 gwei tip) that cast 1.9.0's default EIP-1559 estimation violates (tip cap 1 wei) — sends must use `--legacy --gas-price 1000000000`.
- Faucets attempted from this environment:
  - BNB Chain official testnet faucet — web UI, captcha-gated
  - QuickNode BSC testnet faucet — returns the web UI (captcha-gated), no API drip
  - Chainstack faucet API — empty response, no drip
- **To finish the testnet deploy** (1 minute, needs a human at a faucet):
  1. Fund `0x9858d01522CdfFADC6022fc20cDf68988e339a3D` with ~0.05 tBNB from
     https://testnet.bnbchain.org/faucet-smart
  2. Then run:
     ```bash
     source .env.local
     forge create contracts/SentinelRegistry.sol:SentinelRegistry \
       --rpc-url https://bsc-testnet-rpc.publicnode.com \
       --private-key "$SENTINEL_TESTNET_PRIVATE_KEY"
     ```

## Local anvil run (chainId 97) — ✅ DONE 2026-11-10

Same three transactions the testnet deploy will perform, executed against a
local anvil instance (chain-id 97, anvil's unlocked dev account; the instance
was discarded after the run — hashes below are the run's receipts):

| Step | Tx hash |
|---|---|
| Deploy SentinelRegistry → `0x5FbDB2315678afecb367f032d93F642f64180aa3` | (create, see run log) |
| `setPolicy(freeOnly=true, paused=false, maxValuePerTx=0, dailyTxCap=5)` | `0xe312f2f627ea90c3bd1e318c5d657b3854aedab92ef79ffbceecb2b8d6076c93` |
| `logDecision(Agent Ape Club, MINT, BLOCK, SIMULATION_FAILED, 0x0)` | `0xac05dca13186861c9a149b1e8ea9068ad37ac6331ccbb4c0be9347a72a6ebbc6` |

Read-back after the run: `decisionsCount = 1`, decision #0 =
(wallet, 0x31da612e…d9bd5, MINT, BLOCK, SIMULATION_FAILED, 0x0) — the exact
verdict `agent/verify.js` produced against live BSC mainnet state
(the Agent Ape Club free mint still reverts `MintClosed()`).

Reproduce locally any time: `bash script/deploy-local.sh`
