# Contributing

Contributions to `nimagent_lib` are welcome, provided they align with our Zero-Trust philosophy.

## Testing Guidelines
Before submitting a PR, ensure that all tests pass:
```bash
nimble test
```

## Safety Invariants
When modifying core systems, you must respect the following invariant:
- **Canonical integrity checks must use `secureHash`/`contentHash` (from `std/sha1`), never Nim's native `hash()`.**

## Feature Scope
Please note that we are not accepting PRs that:
- Remove safety gates (e.g., `ApprovalCheckpoint`, `FinalPromotionGate`).
- Add auto-promotion coding features that bypass human oversight.
- Introduce unverified, raw file execution.
