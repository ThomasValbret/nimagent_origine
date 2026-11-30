# Cognitive Appliance & Swarm System — Manual

## Overview

This document describes two new subsystems added to `nimagent_lib`:

1. **Cognitive Appliance** (`src/reflexive/`) — a meta-layer that wraps an existing `Agent` with long-horizon task decomposition, structured self-reflection, and targeted questioning.
2. **Swarm System** (`src/swarm/`) — a lightweight multi-agent coordination framework with roles, rights, invocation patterns, and shared memory.

Both systems live in **new directories** and touch **at most two existing files** (`src/nimagent.nim` for exports). They are designed to integrate seamlessly with the existing ReAct loop while remaining modular.

---

## 1. Cognitive Appliance (`src/reflexive/`)

### 1.1 Components

| Module | Responsibility |
|--------|---------------|
| `appliance.nim` | Main wrapper: `CognitiveAppliance` type that orchestrates decomposition, reflection, questioning, and optional swarm dispatch. |
| `long_term_task.nim` | `LongTermTask`, `TaskStep`, and `TaskManager`. Manages step dependencies, checkpoints, retry logic, and persistence. |
| `reflection.nim` | `ReflectionLog` with typed reflections (PostStep, PostTask, OnFailure, etc.). Produces compact summaries for prompt injection. |
| `questioning.nim` | `QuestionQueue` with heuristics to generate clarifying questions before executing ambiguous objectives. |
| `cognitive.nim` | Re-export hub: `import cognitive` → everything. |

### 1.2 Quick Start

```nim
import nimagent
import nimagent/cognitive

let agent = newAgent(name = "Eve", provider = provider, ...)
let cap = newCognitiveAppliance(agent, enableSwarm = true)

# Phase 1: decompose and auto-answer trivial questions
let (task, autoAnswers) = await cap.askAndAnswer("Build a web scraper in Nim")

# Phase 2: run step-by-step
let success = await cap.runTask(task)

# Inspect
if not success:
  echo cap.reflectionLog.buildContextSummary()
```

### 1.3 Key Behaviors

- **Decomposition**: Heuristic rules based on verbs (`build`, `design`, `review`, …). In production, replace with LLM-based decomposition.
- **Questioning**: `askAndAnswer` returns both a `LongTermTask` and a list of auto-resolved questions. Pending critical questions are kept in the queue for human or LLM resolution.
- **Reflections**: Automatically generated after each step and at task completion. Injected into the next inference context to prevent repeated mistakes.
- **Swarm dispatch**: When `enableSwarm = true`, the appliance maps each step to a guessed role (`coder`, `reviewer`, `architect`, …) and enqueues it on the orchestrator.

---

## 2. Swarm System (`src/swarm/`)

### 2.1 Components

| Module | Responsibility |
|--------|---------------|
| `subagent.nim` | `SubAgent` — lightweight agent with role, rights, local tools, memory, lifecycle, and diagnostics. |
| `orchestrator.nim` | `Orchestrator` — swarm conductor: spawns agents, routes tasks, monitors health, auto-scales, and produces periodic reflection reports. |
| `invocation.nim` | Invocation primitives: `sync`, `async`, `pipeline`, `fanOut`, `mapReduce`. |
| `rights.nim` | `RightsProfile` with `Permission` enum and tier-based defaults (`Worker`, `Specialist`, `Lead`, `Orchestrator`). |
| `memory_bridge.nim` | `MemoryBridge` — multi-tier shared memory (`Ephemeral`, `Session`, `Persistent`, `Global`) with ACL and TTL. |
| `swarm_tools.nim` | Swarm-specific tools (`spawnSubagent`, `listSubagents`, `sendMessage`, `checkSwarmHealth`, …) ready for `llmTool` registration. |
| `roles/*.nim` | 10 specialized prompt modules for `architect`, `coder`, `reviewer`, `tester`, `security`, `optimizer`, `researcher`, `librarian`, `debugger`, `orchestrator`. |
| `swarm.nim` | Re-export hub: `import swarm` → everything. |

### 2.2 Quick Start

```nim
import nimagent
import nimagent/swarm

# Create orchestrator
let orc = newOrchestrator()

# Spawn a specialist
let coder = orc.spawnAgent("coder")
let reviewer = orc.spawnAgent("reviewer")

# Enqueue tasks
let taskId = orc.enqueueTask("Implement Nim cache", "coder", priority = 1)

# Run dispatch loop (background async fiber)
asyncCheck orc.runDispatchLoop()

# Reflect on state
echo orc.reflectOnSwarmState()
```

### 2.3 Invocation Patterns

```nim
let ctx = InvocationContext(callerId: "main", taskId: "T1", mode: imSync)

# Sync single agent
let out = await invokeSync(coder, prompt, ctx)

# Pipeline: architect -> coder -> reviewer
let pipeResult = await invokePipeline(@[architect, coder, reviewer], prompt, ctx)

# Fan-out: same prompt to 3 reviewers, gather all
let fanResult = await invokeFanOut(@[rev1, rev2, rev3], prompt, ctx)

# Map-reduce: split items across agents, then synthesize
let mrResult = await invokeMapReduce(
  @[agent1, agent2], items, mapPrompt, ctx, reducer = synthesizer
)
```

### 2.4 Rights and Tiers

| Tier | Permissions | Can Delegate To | Typical Use |
|------|------------|-----------------|-------------|
| `TierWorker` | `{pRead, pExec}` | none | Single-task execution, narrow scope |
| `TierSpecialist` | `{pRead, pWrite, pExec, pNetwork, pFileSystem}` | `reviewer`, `tester` | Domain experts |
| `TierLead` | Specialist + `pDelegate` | 2–3 worker roles | Coordinates small groups |
| `TierOrchestrator` | Full set | All roles | Meta-agent, swarm manager |

Rights profiles are **pre-configured** per role:
- `makeCoderRights()` → `allowedTools`: readFile, writeFile, editFile, compileCheck, …
- `makeReviewerRights()` → read-only tools + search
- `makeSecurityRights()` → read + network + security-specific filtering

Override at spawn time if needed:
```nim
var cfg = defaultSubAgentConfig("coder", "orchestrator")
cfg.rights = makeCoderRights()
cfg.rights.maxConcurrentTasks = 5
```

### 2.5 Memory Bridge Tiers

```nim
let bridge = newMemoryBridge("memory.json")

# Ephemeral: lasts one inference step
bridge.store("context", "agent_1", "context", tier = mtEphemeral)

# Session: survives one task
bridge.store("plan", "agent_1", "plan", tier = mtSession, sharedWith = @["agent_2"])

# Persistent: written to disk, reloaded on restart
bridge.store("learnings", "agent_1", "knowledge", tier = mtPersistent)

# Global: visible to all agents with `pMemoryAll`
bridge.store("global_rules", "system", "policy", tier = mtGlobal)

# Prune expired entries
bridge.pruneExpired()
bridge.savePersistent()
```

---

## 3. Integration with Existing Agent Loop

### 3.1 Minimal Integration (1 file touched)

In `src/nimagent.nim`:
```nim
import swarm/swarm
export swarm
import cognitive/cognitive
export cognitive
```

Done. Every consumer of `import nimagent` now has access to the full cognitive + swarm API.

### 3.2 Enabling Swarm Mode in an Agent

```nim
let agent = newAgent(name = "Eve", provider = provider, ...)
let cap = newCognitiveAppliance(agent, enableSwarm = true)

# The appliance automatically:
# 1. Decomposes objectives into steps
# 2. Selects roles per step
# 3. Dispatches to the orchestrator
# 4. Collects results into memory_bridge
# 5. Runs post-step and post-task reflections
```

### 3.3 Event Bus Wiring

The existing `EventBus` (`src/swarm/bus.nim`) is reused. The orchestrator publishes on topics:
- `swarm.task.enqueued`
- `swarm.agent.spawned`
- `swarm.agent.unhealthy`
- `swarm.agent.retired`
- `subagent.result`

Agents can subscribe to topics for reactive coordination without polling.

---

## 4. Role Prompts (`src/prompts/roles/`)

Each role has a dedicated `.nim` file exporting a single `makeXxxPrompt(): string` proc. These are aggregated by `roles/prompts.nim` and consumed by the orchestrator during agent spawn.

| Role | Focus |
|------|-------|
| **Architect** | System decomposition, contracts, resilience |
| **Coder** | Correct, idiomatic implementation |
| **Reviewer** | Critical code audit with severity levels (`MUST`/`SHOULD`/`CONSIDER`) |
| **Tester** | Property-based, boundary, negative tests |
| **Security** | Threat model, input validation, secrets, access control |
| **Optimizer** | Profile-driven performance tuning |
| **Researcher** | Multi-source triangulation, synthesis |
| **Librarian** | Documentation hygiene, context retrieval |
| **Debugger** | Root-cause analysis, reproduction, prevention |
| **Orchestrator** | Meta-coordination, load balancing, health monitoring |

---

## 5. Testing & Verification

### 5.1 Compile-Check All New Modules

```bash
cd /home/quentin/Work/nim/nimagent_lib
nim check src/reflexive/cognitive.nim
nim check src/swarm/swarm.nim
nim check src/nimagent.nim
```

### 5.2 Smoke Test

```bash
nim c -r src/Eve.nim            # existing smoke test
nim check src/nimagent.nim      # full export check
```

---

## 6. Design Decisions & Caveats

### 6.1 `ref` Usage
Both `SubAgent` and `Orchestrator` are `ref object` to allow shared mutable state between the dispatch loop and the main agent. This matches the existing codebase pattern.

### 6.2 Async Compatibility
All async procs use `Future` from `utils/async_compat.nim`, which abstracts over `std/asyncdispatch` and `chronos` via `when defined(useChronos)`.

### 6.3 Multi-Provider Support
Each `SubAgent` carries its own `ProviderConfig`. In production, replace the placeholder `execute` stub in `subagent.nim` with actual LLM calls through the configured provider.

### 6.4 No Existing Code Changes
Only `src/nimagent.nim` was modified (2 imports added). All implementation is in `src/reflexive/` and `src/swarm/`.

---

## 7. Next Steps for Developers

1. **Replace heuristic decomposition** with LLM-driven planning.
2. **Add persistent task queue** (SQLite / JSONL) to survive restarts.
3. **Implement actual async LLM execution** in `SubAgent.execute` beyond the current stub.
4. **Add health-check cron** inside `Orchestrator.runDispatchLoop`.
5. **Wire `memory_bridge` into the existing M6 memory system** for unified episodic/semantic/procedural/prospective layers.

---

## 8. Harness Architecture Evolution

As `nimagent_lib` matures, the cognitive and autonomous responsibilities have been strictly separated to prevent architectural entanglement. The framework now guarantees three independent execution layers (Harnesses):

### 8.1. `autonomous_harness` (The Mechanical Layer)
This layer handles pure execution, background loop management, and OS-level integrations.
* **`threading_chat.nim` (formerly `chatautonomous.nim`)**: This module has been renamed to clarify its role. It is NOT an intelligent Chat AI. It is strictly a **mechanical wheel** that spawns an OS thread to deposit standard input (`stdin.readLine()`) into a channel without blocking the main event loop. It acts as a polite, dumb "mailbox" (CommsOfficer) connecting the human to the async Swarm.

### 8.2. `cognitive_harness` (The Reactive Observer)
The M1-M17 pipeline. This layer acts as an external **evaluator and reflector**. It observes the outputs of the agents *after* they act, extracts semantic graphs (M6), checks safety rules, and generates insights. It is strictly **reactive** and does not fundamentally alter the System 2 thinking of the agent *before* it speaks.

### 8.3. `contextual_safety_runtime` (The Proactive DeepBrain / Architect)
A newly "sanctuarized" module dedicated entirely to advanced **System 2 Reflection** and pre-generation context injection.
* **Purpose**: To turn a standard LLM into an "Architect" or "DeepBrain".
* **Mechanism**: Intercepts the execution cycle *before* the LLM generates a response. It forcefully injects dense contextual history (RAG, episodic memories) and enforces strict JSON schemas requiring Chain-of-Thought (Scratchpads) and self-critique. It handles the "Teacher" role in the Teacher-Student / Architect-Coder swarm pattern.
