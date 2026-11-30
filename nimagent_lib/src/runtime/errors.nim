## nimagent - Runtime Errors
## Unified error handling for the framework.
## Single source of truth for error types.
##
## Provides:
##   - AppError: structured error type
##   - OperationResult[T]: lightweight Result-like type (no external dependency)
##   - catchAsync / wrapToolAction: async-safe wrappers
##   - catchToSink: captures errors into an optional ErrorSink

import std/[strformat, strutils, json]
import ../utils/async_compat
import ../tools/registry
import ./trace
import ./comm/error_sink

type
  ErrorKind* = enum
    ekNone
    ekIO              ## Input/output error
    ekNetwork         ## Network error
    ekParse           ## Parsing error
    ekValidation      ## Validation error
    ekLLM             ## LLM provider error
    ekTool            ## Tool execution error
    ekConfig          ## Configuration error
    ekEmbedding       ## Embedding error
    ekSearch          ## Vector search error
    ekMemory          ## Memory management error
    ekUnknown

  AppError* = object
    kind*: ErrorKind
    message*: string
    context*: string
    sourceError*: string

  OperationResult*[T] = object
    ok*: bool
    value*: T
    error*: AppError

proc newAppError*(kind: ErrorKind, message: string, context: string = ""): AppError =
  AppError(kind: kind, message: message, context: context)

proc wrapException*(e: ref Exception, context: string, defaultKind: ErrorKind = ekUnknown): AppError =
  ## Converts a Nim exception into an AppError.
  ## Auto-detects certain error categories.
  let msg = e.msg
  var kind = defaultKind

  if "json" in msg.toLowerAscii() or "parse" in msg.toLowerAscii():
    kind = ekParse
  elif "http" in msg.toLowerAscii() or "connection" in msg.toLowerAscii():
    kind = ekNetwork
  elif "io" in msg.toLowerAscii() or "file" in msg.toLowerAscii():
    kind = ekIO
  elif "embed" in msg.toLowerAscii():
    kind = ekEmbedding
  elif "llm" in msg.toLowerAscii() or "api" in msg.toLowerAscii():
    kind = ekLLM

  AppError(kind: kind, message: fmt"Error in {context}", context: context, sourceError: msg)

proc formatError*(err: AppError): string =
  let ctx = if err.context.len > 0: fmt" [{err.context}]" else: ""
  let src = if err.sourceError.len > 0: fmt" : {err.sourceError}" else: ""
  fmt"{err.message}{ctx}{src}"

proc toJsonError*(err: AppError): JsonNode =
  %*{
    "error": true,
    "kind": $err.kind,
    "message": err.message,
    "context": err.context,
    "source": err.sourceError
  }

proc raiseConfigError*(message: string) =
  raise newException(ValueError, "Configuration: " & message)

# ── Async-safe wrappers ──

proc catchAsync*(context: string, body: proc(): Future[ToolResult] {.async.}): Future[ToolResult] {.async.} =
  ## Catches all exceptions and returns a ToolResult error.
  try:
    return await body()
  except Exception as e:
    let err = wrapException(e, context)
    return ToolResult(status: tsError, data: "Error: " & formatError(err), metadata: nil)

proc wrapToolAction*(context: string, impl: proc(): Future[ToolResult] {.async.}): Future[ToolResult] {.async.} =
  ## ToolAction-specific wrapper. Guarantees no unhandled exceptions.
  try:
    return await impl()
  except Exception as e:
    return ToolResult(status: tsError, data: "Error executing '" & context & "': " & e.msg, metadata: nil)

# ── Result-like helpers ──

proc newOperationResult*[T](value: T): OperationResult[T] =
  ## Creates a successful OperationResult.
  OperationResult[T](ok: true, value: value)

proc newOperationError*[T](err: AppError): OperationResult[T] =
  ## Creates a failed OperationResult.
  OperationResult[T](ok: false, error: err)

proc wrapInResult*[T](body: proc(): T): OperationResult[T] =
  ## Executes a proc and wraps the result or exception in an OperationResult.
  try:
    newOperationResult(body())
  except Exception as e:
    newOperationError[T](wrapException(e, "wrapInResult"))

proc catchToSink*(body: proc(), sink: ErrorSink, source: string) =
  ## Executes a proc and captures any exception into the ErrorSink.
  ## If sink is nil, falls back to traceError.
  try:
    body()
  except Exception as e:
    let err = wrapException(e, source)
    if sink != nil:
      pushError(sink, source, formatError(err), sevError)
    else:
      traceError(source, formatError(err))

proc catchToSinkAsync*(sink: ErrorSink, source: string, body: proc(): Future[void] {.async.}): Future[void] {.async.} =
  ## Async variant of catchToSink.
  try:
    await body()
  except Exception as e:
    let err = wrapException(e, source)
    if sink != nil:
      pushError(sink, source, formatError(err), sevError)
    else:
      traceError(source, formatError(err))