## nimagent - Error Sink
## Optional structured error capture module.
## Lives in runtime/comm/ and is imported explicitly by modules that need it.
## Not imported by default in nimagent.nim to keep the core lean.

import std/[json, times, strformat]

type
  SinkSeverity* = enum
    sevWarning
    sevError
    sevFatal

  SinkEntry* = object
    timestamp*: DateTime
    source*: string
    message*: string
    severity*: SinkSeverity

  ErrorSink* = ref object
    entries*: seq[SinkEntry]
    maxEntries*: int

proc newErrorSink*(maxEntries: int = 100): ErrorSink =
  ## Creates a new ErrorSink with a sliding window.
  ErrorSink(entries: @[], maxEntries: maxEntries)

proc pushError*(sink: ErrorSink, source, message: string, severity: SinkSeverity = sevError) =
  ## Adds an error entry to the sink.
  if sink == nil: return
  let entry = SinkEntry(
    timestamp: now(),
    source: source,
    message: message,
    severity: severity
  )
  sink.entries.add(entry)
  if sink.entries.len > sink.maxEntries:
    sink.entries.delete(0)

proc pushWarning*(sink: ErrorSink, source, message: string) =
  ## Convenience wrapper for warnings.
  pushError(sink, source, message, sevWarning)

proc hasErrors*(sink: ErrorSink, minSeverity: SinkSeverity = sevWarning): bool =
  ## Returns true if there are entries at or above the given severity.
  if sink == nil: return false
  for e in sink.entries:
    if e.severity >= minSeverity:
      return true
  return false

proc lastError*(sink: ErrorSink): SinkEntry =
  ## Returns the last entry, or a default empty entry if none.
  if sink == nil or sink.entries.len == 0:
    return SinkEntry(timestamp: now(), source: "", message: "", severity: sevWarning)
  return sink.entries[^1]

proc clear*(sink: ErrorSink) =
  ## Clears all entries.
  if sink != nil:
    sink.entries.setLen(0)

proc toJson*(sink: ErrorSink): JsonNode =
  ## Exports all entries as JSON for audit (e.g. passe24).
  if sink == nil:
    return %*{"entries": []}
  var arr = newJArray()
  for e in sink.entries:
    arr.add(%*{
      "timestamp": e.timestamp.format("yyyy-MM-dd'T'HH:mm:ss"),
      "source": e.source,
      "message": e.message,
      "severity": $e.severity
    })
  return %*{"entries": arr}

proc formatLast*(sink: ErrorSink): string =
  ## Human-readable last error for quick display.
  let e = sink.lastError
  if e.source.len == 0: return "(no errors)"
  fmt"[{e.source}] {e.message} ({e.severity})"
