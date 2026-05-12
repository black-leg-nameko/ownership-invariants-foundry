# Artifact Mapping

This artifact operationalizes the paper's ownership-invariant semantics through an adapter
interface. The adapter is responsible for translating a concrete system's chain state, bridge
events, and off-chain observations into the finite read model consumed by the tests.

## Invariant mapping

| Paper invariant | Foundry check | Adapter evidence |
|---|---|---|
| (a) Unique legitimate owner | `invariant_A_uniqueLegitimateOwner` | normalized `candidateOwners(tokenId)` set |
| (b) Cross-domain consistency, safety | `invariant_B_noOrphanMint` | per-operation `lockCount` and `mintCount` |
| (c) Temporal consistency | `invariant_C_finalizedChangesAreExplained` | `finalSeq`, `interpSeq`, `lastOwnEventSeq` |
| (d) Determinism under same observations | `invariant_D_noDeterminismConflict` | normalized observation hashes and conflict counter |
| (e) Causal closure | `invariant_E_causalClosureAndConsumeOnce` | lock/send/mint counts and sequence order |
| (f) Supply conservation | `invariant_F_supplyConservation` | locked, minted, and in-flight amounts |

## Adapter obligations

A concrete adapter should:

1. Define the finite token, operation, and token-class universes under test.
2. Normalize owner candidates so `candidateOwners` returns unique nonzero candidates.
3. Record finalized ownership-relevant history and sequence numbers for ownership-changing events.
4. Expose operation-instance counters for lock, send, mint, and consume status.
5. Track quantity accounting for locked, minted, and in-flight amounts.
6. Normalize observations deterministically under the declared interpretation policy.
7. Increment `determinismViolationCount` when the same normalized observation maps to different
   interpretations.

## What the artifact does not claim

The artifact does not provide a universal proof, a full live-monitoring implementation, or a
turnkey adapter for every bridge. It provides falsification targets and a reusable interface for
connecting concrete systems to the paper's invariants.
