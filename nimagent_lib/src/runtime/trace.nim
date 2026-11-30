## nimagent - Runtime Tracing & Logging
## Unified tracing module with console display and file persistence.
## Single source of truth for all logging in the framework.
##
## Three trace modes:
##   tmNul   — Silent. No console, no file, no ErrorSink.
##   tmError — Errors only. Console + file + ErrorSink active.
##   tmFull  — Everything. Console + file + ErrorSink active.

import std/[terminal, times, os]

type
  LogLevel* = enum
    lvlDebug, lvlInfo, lvlAction, lvlAgent, lvlError

  TraceMode* = enum
    tmNul   ## Silent: no output, no ErrorSink, no file logging
    tmError ## Errors only: traceError visible, ErrorSink active
    tmFull  ## Full trace: all levels visible, ErrorSink active

var
  currentTraceMode* = tmError
  logDirectory* = "logs"
  enableFileLog* = true
  sessionLogFile*: string = ""

# ── Mode management ──

proc setTraceMode*(mode: TraceMode) =
  ## Changes the global trace mode at runtime.
  currentTraceMode = mode

proc isTraceActive*(): bool =
  ## Returns true if any tracing is enabled (not tmNul).
  currentTraceMode != tmNul

proc isErrorSinkActive*(): bool =
  ## Returns true if ErrorSink should be active (tmError or tmFull).
  currentTraceMode in {tmError, tmFull}

# ── Backward compatibility ──

proc setLogLevel*(level: LogLevel) {.deprecated: "Use setTraceMode(tmNul/tmError/tmFull) instead".} =
  ## Deprecated. Maps LogLevel to TraceMode for backward compatibility.
  case level:
    of lvlDebug, lvlInfo, lvlAction, lvlAgent: currentTraceMode = tmFull
    of lvlError: currentTraceMode = tmError

# ── Internal helpers ──

proc initLogger*(dir: string = "logs", fileLog: bool = true) =
  ## Initializes the logging system.
  ## Creates a `logs/` directory and a unique session file.
  logDirectory = dir
  enableFileLog = fileLog
  if enableFileLog:
    try:
      createDir(logDirectory)
      let timeStr = now().format("yyyy-MM-dd") & "_" & now().format("HH-mm-ss")
      sessionLogFile = logDirectory / "session_" & timeStr & ".log"
    except CatchableError:
      stderr.write("[trace] Warning: could not create log directory\n")
      enableFileLog = false

proc shouldLog*(level: LogLevel): bool =
  ## Returns true if the given level should be emitted in current mode.
  case currentTraceMode:
    of tmNul: return false
    of tmError: return level == lvlError
    of tmFull: return true

proc logMessage*(level: LogLevel, agentName, message: string) =
  ## Logs a message to console and file according to current trace mode.
  ## Marked gcsafe via cast because trace globals are accessed sequentially
  ## (single-threaded or async-scheduled, never concurrently).
  if not shouldLog(level): return

  let timeStr = now().format("HH:mm:ss")

  var prefix = ""
  var color = fgWhite

  case level:
    of lvlDebug:
      prefix = "[DEBUG]"
      color = fgBlue
    of lvlInfo:
      prefix = "[INFO]"
      color = fgCyan
    of lvlAction:
      prefix = "[ACTION]"
      color = fgMagenta
    of lvlAgent:
      prefix = "[AGENT]"
      color = fgYellow
    of lvlError:
      prefix = "[ERROR]"
      color = fgRed

  {.cast(gcsafe).}:
    # Console output
    try:
      styledEcho fgBlack, styleDim, timeStr, " ", color, styleBright, prefix,
        " [", agentName, "] ", fgDefault, message
    except CatchableError:
      stderr.write(timeStr & " " & prefix & " [" & agentName & "] " & message & "\n")

    # File logging
    if enableFileLog:
      if sessionLogFile == "":
        initLogger()
      if sessionLogFile != "":
        let plainLog = timeStr & " " & prefix & " [" & agentName & "] " & message & "\n"
        try:
          let f = open(sessionLogFile, fmAppend)
          f.write(plainLog)
          f.close()
        except CatchableError:
          stderr.write("[trace] Warning: could not write to log file\n")

# ── Public API (short aliases) ──
## All public trace procs are marked gcsafe via cast because they access
## global mutable state (currentTraceMode, sessionLogFile) sequentially.

proc traceDebug*(agentName, message: string) {.gcsafe.} =
  {.cast(gcsafe).}: logMessage(lvlDebug, agentName, message)

proc traceInfo*(agentName, message: string) {.gcsafe.} =
  {.cast(gcsafe).}: logMessage(lvlInfo, agentName, message)

proc traceAction*(agentName, message: string) {.gcsafe.} =
  {.cast(gcsafe).}: logMessage(lvlAction, agentName, message)

proc traceAgent*(agentName, title, content: string) {.gcsafe.} =
  {.cast(gcsafe).}: logMessage(lvlAgent, agentName, title & ": " & content)

proc traceError*(agentName, message: string) {.gcsafe.} =
  {.cast(gcsafe).}: logMessage(lvlError, agentName, message)

# ── Agent-specific trace files (for debugging prompts/JSON) ──

proc traceAgentToFile*(agentName: string, title: string, content: string) {.gcsafe.} =
  ## Creates a separate trace file for a specific agent.
  ## Marked gcsafe via cast because trace globals are accessed sequentially.
  {.cast(gcsafe).}:
    if currentTraceMode == tmNul: return
    if not enableFileLog: return
    if sessionLogFile == "":
      initLogger()

    let traceFile = logDirectory / agentName & "_trace.md"
    try:
      let f = open(traceFile, fmAppend)
      let timeStr = now().format("HH:mm:ss")
      f.write("### " & timeStr & " - " & title & "\n")
      f.write(content & "\n\n---\n\n")
      f.close()
    except CatchableError:
      stderr.write("[trace] Warning: could not write agent trace file\n")