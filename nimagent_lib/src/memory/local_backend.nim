# nimagent - Local Memory Backend
# =================================
# Simple file-based backend: JSON for messages, JSONL for action logs.
# Zero external dependencies. Works without any server.

import std/[json, os, strutils, times, locks]
import ./backend

## ─── Local Backend ───

type
  LocalMemoryBackend* = ref object of MemoryBackend
    ## File-based backend. Stores messages as JSON and actions as JSONL.
    basePath*: string      ## Directory for storage (default: ".")
    prefix*: string        ## File prefix (default: agent name)
    actionLog*: string     ## Path to JSONL action log
    messageFile*: string   ## Path to message snapshot
    lock*: Lock

proc newLocalMemoryBackend*(prefix: string = "agent",
                            basePath: string = "."): LocalMemoryBackend =
  ## Creates a new local file backend.
  result = LocalMemoryBackend(
    basePath: basePath,
    prefix: prefix,
    actionLog: basePath / prefix & "_actions.jsonl",
    messageFile: basePath / prefix & "_memory.json",
    lock: Lock()
  )
  initLock(result.lock)

proc ensureDir*(b: LocalMemoryBackend) =
  if b.basePath != "." and not dirExists(b.basePath):
    createDir(b.basePath)

method isAvailable*(b: LocalMemoryBackend): bool = true

method saveMessages*(b: LocalMemoryBackend, agentName: string, data: JsonNode) =
  ## Persists message history to JSON.
  withLock b.lock:
    b.ensureDir()
    let path = b.basePath / (if agentName.len > 0: agentName else: b.prefix) & "_memory.json"
    writeFile(path, data.pretty())

method loadMessages*(b: LocalMemoryBackend, agentName: string): JsonNode =
  ## Restores message history from JSON.
  let path = b.basePath / (if agentName.len > 0: agentName else: b.prefix) & "_memory.json"
  if not fileExists(path):
    return newJNull()
  try:
    return parseFile(path)
  except:
    return newJNull()

method logAction*(b: LocalMemoryBackend, rec: AgentActionRecord) =
  ## Appends an action record to the JSONL log.
  withLock b.lock:
    b.ensureDir()
    let entry = %*{
      "timestamp": rec.timestamp,
      "tool": rec.tool,
      "target": rec.target,
      "args": rec.args,
      "result": rec.result,
      "objective": rec.objective
    }
    let line = $entry & "\n"
    let f = open(b.actionLog, fmAppend)
    f.write(line)
    f.close()

method hasBeenDone*(b: LocalMemoryBackend, tool, target, args: string): bool =
  ## Scans the JSONL log for a matching successful action.
  if not fileExists(b.actionLog):
    return false
  withLock b.lock:
    let f = open(b.actionLog, fmRead)
    defer: f.close()
    while not f.endOfFile():
      let line = f.readLine()
      if line.strip().len == 0: continue
      try:
        let entry = parseJson(line)
        if entry.hasKey("tool") and entry["tool"].getStr == tool and
           entry.hasKey("target") and entry["target"].getStr == target and
           entry.hasKey("args") and entry["args"].getStr == args:
          return true
      except:
        continue
    return false

method recallContext*(b: LocalMemoryBackend, objective: string, limit: int = 5): seq[string] =
  ## Simple text search in the JSONL log.
  if not fileExists(b.actionLog):
    return @[]
  let terms = objective.toLowerAscii().splitWhitespace()
  if terms.len == 0:
    return @[]
  withLock b.lock:
    let f = open(b.actionLog, fmRead)
    defer: f.close()
    var matches: seq[string] = @[]
    while not f.endOfFile() and matches.len < limit:
      let line = f.readLine()
      if line.strip().len == 0: continue
      let lower = line.toLowerAscii()
      var score = 0
      for t in terms:
        if t in lower:
          score += 1
      if score > 0:
        try:
          let entry = parseJson(line)
          var summary = entry["tool"].getStr & " → " & entry["target"].getStr
          if entry.hasKey("result"):
            summary &= " | " & entry["result"].getStr
          matches.add(summary)
        except:
          matches.add(line)
    return matches

method sync*(b: LocalMemoryBackend) =
  ## No-op: local backend writes synchronously.
  discard

method logDesignDecision*(b: LocalMemoryBackend, target, reason: string;
                          alternativesConsidered: seq[string] = @[]) =
  ## Logs a design decision as a special action entry.
  let rec = AgentActionRecord(
    timestamp: epochTime(),
    tool: "DesignDecision",
    target: target,
    args: reason,
    result: alternativesConsidered.join(", "),
    objective: "design_justification"
  )
  b.logAction(rec)
