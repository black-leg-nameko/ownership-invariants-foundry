# Ownership Invariants Foundry Artifact

This repository contains a small Foundry artifact for the paper
*A Formal Semantics of Ownership for Multi-Chain NFT Systems*.

The artifact is intentionally a reusable scaffold rather than a turnkey verifier for arbitrary
bridges. It exposes the adapter boundary used in the paper and maps the six ownership invariants
to executable Foundry invariant checks.

## What is included

- `src/interfaces/IOwnershipSystem.sol`: adapter/probe interface.
- `src/adapter/OwnershipSystemAdapter.sol`: abstract adapter skeleton for production systems.
- `src/mock/MockOwnershipSystem.sol`: safe toy lock-and-mint model for local smoke testing.
- `test/invariant/TaxonomyHandler.t.sol`: fuzz action handler.
- `test/invariant/TaxonomyInvariants.t.sol`: invariant suite for properties (a)--(f).
- `ARTIFACT.md`: mapping from paper definitions to code checks and adapter obligations.

## Quick start

Install Foundry and forge-std, then run:

```bash
forge install foundry-rs/forge-std
forge test --match-path test/invariant/TaxonomyInvariants.t.sol -vv
```

By default, the invariant suite deploys `MockOwnershipSystem`. To test a real bridge or
prototype, implement `IOwnershipSystem` in an adapter and replace the deployment in
`TaxonomyInvariants.setUp()`.

## Scope

The suite directly checks state-level fragments of:

- (a) unique legitimate owner,
- (b) no orphan mint, safety fragment only,
- (e) causal closure and consume-once,
- (f) supply conservation with in-flight accounting.

It checks (c) temporal consistency and (d) determinism through adapter-supplied instrumentation:
sequence counters, finalized ownership-relevant history, deterministic observation normalization,
and same-observation/different-interpretation conflict counters.

Passing these tests is not a proof of the paper-level definitions. A failing test is a concrete
counterexample to the instantiated adapter check.
