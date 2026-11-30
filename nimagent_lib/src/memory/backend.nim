# nimagent - Memory Backend Interface
# =====================================
# Polymorphic backend for agent memory persistence.
# Allows the agent to log actions, recall context, and sync state
# without knowing whether the backend is local (JSON files) or remote (Hub).
#
# Usage:
#   import nimagent/memory/backend
#
#   let backend = newLocalMemoryBackend("my_agent")  # or newHubMemoryBackend(url)
#   agent.memory.backend = backend

import std/json

## ─── Action Record ───

type
  AgentActionRecord* = object
    ## Record of a single tool/action invocation performed by the agent.
    timestamp*: float
    tool*: string
    target*: string
    args*: string
    result*: string
    objective*: string  ## High-level objective this action contributes to

## ─── Abstract Backend ───

type
  MemoryBackend* = ref object of RootObj
    ## Abstract memory backend. All operations are optional (no-op defaults).
    ## Concrete backends override methods they support.

method isAvailable*(b: MemoryBackend): bool {.base.} =
  ## Whether this backend is currently reachable/functional.
  false

method logAction*(b: MemoryBackend, rec: AgentActionRecord) {.base.} =
  ## Persist an action record (idempotence + traceability).
  discard

method hasBeenDone*(b: MemoryBackend, tool, target, args: string): bool {.base.} =
  ## Check if an identical action was already performed in this session.
  false

method recallContext*(b: MemoryBackend, objective: string, limit: int = 5): seq[string] {.base.} =
  ## Retrieve past action summaries relevant to the given objective.
  @[]

method sync*(b: MemoryBackend) {.base.} =
  ## Flush any buffered state to persistent storage.
  discard

method saveMessages*(b: MemoryBackend, agentName: string, data: JsonNode) {.base.} =
  ## Persist the agent's message history (short-term memory snapshot).
  discard

method loadMessages*(b: MemoryBackend, agentName: string): JsonNode {.base.} =
  ## Restore the agent's message history.
  newJNull()

method logDesignDecision*(b: MemoryBackend, target, reason: string,
                          alternativesConsidered: seq[string] = @[]) {.base.} =
  ## Log a design decision with mandatory justification (why + alternatives).
  discard
