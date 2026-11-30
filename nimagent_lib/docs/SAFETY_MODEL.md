# Safety Model

`nimagent_lib` enforces a strict Zero-Trust philosophy for agent actions. Safety is not an afterthought; it is structurally embedded in the execution loop.

## 1. Read-Only by Default
Agents instantiate with read-only permissions on their environment. Any write operation must be explicitly requested, proposed as a patch, and verified.

## 2. ProjectWorkspacePolicy
The `ProjectWorkspace` dictates exactly what paths an agent can see or touch. Path traversal is impossible by design.

## 3. ContextViews vs Raw Evidence
Agents do not read raw files blindly. They consume `ContextViews`, which are sanitized, bounded representations of the workspace, ensuring no accidental execution or ingestion of hostile payloads.

## 4. RAG is a Hint, Never Evidence
Retrieval-Augmented Generation (RAG) is treated purely as a heuristic hint. **RAG is hint, not evidence.** Agents must strictly verify any information retrieved from semantic searches before using it in a proposal.

## 5. MissionLoop Bounded by maxSteps
A `MissionLoop` cannot run indefinitely. It is strictly bounded by a `maxSteps` counter to prevent runaway agentic loops and infinite spending.

## 6. ApprovalCheckpoint
Before any structural decision or phase transition is made, an `ApprovalCheckpoint` halts execution to require explicit human (or deterministic policy) validation.

## 7. FinalPromotionGate
Patch proposals created in a sandbox must pass the `FinalPromotionGate`. The promotion is guarded and not default. Even if a patch passes tests in the sandbox, human approval is structurally required if the policy mandates it.

## 8. ModelSuitabilityGate
Not all models can do all tasks. The `ModelSuitabilityGate` verifies that the current provider has the required capabilities (e.g., tool-use, context length) before starting a mission.

## 9. Background Jobs constraints
Background Jobs are strictly bounded and **read-only**. They can analyze, search, and map, but they cannot mutate state.

## 10. Trace Export / Replay / Compare
All mission executions are heavily traced. Traces can be exported, replayed, and compared to audit an agent's reasoning.

## 11. Canonical Integrity Invariant
**Canonical integrity checks must use `secureHash`/`contentHash` (from `std/sha1`), never Nim's native `hash()`.** Nim's native hash is randomized per run and unsuitable for cryptographic file integrity across sandboxes.
