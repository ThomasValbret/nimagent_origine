# nimagent - Hub Memory Backend
# ================================
# HTTP client for the Synaptex-DeepHub memory hub.
# Speaks the neutral JSON grammar defined in the hub's GRAMMAR.md.
#
# Usage:
#   let hub = newHubMemoryBackend("http://localhost:17471")
#   if hub.isAvailable:
#     agent.memory.backend = hub

import std/[json, strutils, times, locks]
import ../utils/http_compat
import ../utils/async_compat
import ./backend

## ─── Hub Backend ───

type
  HubMemoryBackend* = ref object of MemoryBackend
    ## Remote backend talking to a Synaptex-DeepHub instance.
    url*: string
    ownerRef*: string
    scope*: string
    client*: HttpCompatClient
    lock*: Lock
    availableCached*: bool
    lastHealthCheck*: float

proc newHubMemoryBackend*(url: string = "http://localhost:17471",
                          ownerRef: string = "nimagent",
                          scope: string = "session"): HubMemoryBackend =
  ## Creates a new hub backend. Does not verify connectivity yet (lazy check).
  var cleanUrl = url
  while cleanUrl.endsWith("/"):
    cleanUrl.setLen(cleanUrl.len - 1)
  result = HubMemoryBackend(
    url: cleanUrl,
    ownerRef: ownerRef,
    scope: scope,
    client: newHttpCompatClient(),
    lock: Lock(),
    availableCached: false,
    lastHealthCheck: 0.0
  )
  initLock(result.lock)

proc healthEndpoint(b: HubMemoryBackend): string =
  b.url & "/health"

proc apiEndpoint(b: HubMemoryBackend): string =
  b.url & "/api/v1/hub"

method isAvailable*(b: HubMemoryBackend): bool =
  ## Checks hub health, with 5-second caching to avoid flooding.
  let now = epochTime()
  withLock b.lock:
    if (now - b.lastHealthCheck) < 5.0:
      return b.availableCached
    b.lastHealthCheck = now
  try:
    let resp = waitFor b.client.get(b.healthEndpoint())
    let ok = resp.is2xx and resp.body.contains("\"status\": \"ok\"")
    withLock b.lock:
      b.availableCached = ok
    return ok
  except:
    withLock b.lock:
      b.availableCached = false
    return false

method logAction*(b: HubMemoryBackend, rec: AgentActionRecord) =
  ## Logs an action via the hub's log_invocation endpoint.
  let payload = %*{
    "action": "log_invocation",
    "tool": rec.tool,
    "target": rec.target,
    "args": rec.args,
    "result_summary": rec.result,
    "status": "success",
    "strict_continuity": false,
    "owner_ref": b.ownerRef
  }
  try:
    let resp = waitFor b.client.postJson(b.apiEndpoint(), $payload)
    if not resp.is2xx:
      echo "[HubBackend] logAction failed: ", resp.code, " ", resp.body
  except:
    echo "[HubBackend] logAction exception: ", getCurrentExceptionMsg()

method hasBeenDone*(b: HubMemoryBackend, tool, target, args: string): bool =
  ## Checks idempotence via the hub's has_been_done endpoint.
  let payload = %*{
    "action": "has_been_done",
    "tool": tool,
    "target": target,
    "args": args,
    "owner_ref": b.ownerRef
  }
  try:
    let resp = waitFor b.client.postJson(b.apiEndpoint(), $payload)
    if not resp.is2xx:
      return false
    let data = parseJson(resp.body)
    if data.hasKey("status") and data["status"].getStr == "ok" and data.hasKey("done"):
      return data["done"].getBool
  except:
    discard
  return false

method recallContext*(b: HubMemoryBackend, objective: string, limit: int = 5): seq[string] =
  ## Searches the hub for relevant memories.
  let payload = %*{
    "action": "search_memory",
    "query": objective,
    "search_mode": "hybrid",
    "limit": limit,
    "owner_ref": b.ownerRef
  }
  try:
    let resp = waitFor b.client.postJson(b.apiEndpoint(), $payload)
    if not resp.is2xx:
      return @[]
    let data = parseJson(resp.body)
    if data.hasKey("status") and data["status"].getStr == "ok" and data.hasKey("results"):
      for hit in data["results"]:
        if hit.hasKey("record") and hit["record"].hasKey("content"):
          var summary = hit["record"]["content"].getStr
          if hit.hasKey("score"):
            summary = "[" & $hit["score"].getFloat & "] " & summary
          result.add(summary)
  except:
    discard

method logDesignDecision*(b: HubMemoryBackend, target, reason: string;
                          alternativesConsidered: seq[string] = @[]) =
  ## Logs a design decision via the hub's log_design_decision endpoint.
  let payload = %*{
    "action": "log_design_decision",
    "target": target,
    "reason": reason,
    "alternatives": alternativesConsidered,
    "owner_ref": b.ownerRef
  }
  try:
    let resp = waitFor b.client.postJson(b.apiEndpoint(), $payload)
    if not resp.is2xx:
      echo "[HubBackend] logDesignDecision failed: ", resp.code, " ", resp.body
  except:
    echo "[HubBackend] logDesignDecision exception: ", getCurrentExceptionMsg()

method sync*(b: HubMemoryBackend) =
  ## No-op: HTTP backend writes synchronously per call.
  discard

method saveMessages*(b: HubMemoryBackend, agentName: string, data: JsonNode) =
  ## Hub does not store raw message snapshots; agent autoSave handles this locally.
  discard

method loadMessages*(b: HubMemoryBackend, agentName: string): JsonNode =
  ## Hub does not store raw message snapshots; agent autoSave handles this locally.
  newJNull()
