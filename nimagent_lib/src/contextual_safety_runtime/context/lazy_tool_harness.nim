import std/[tables, options, strutils, sequtils, times, hashes, sha1, osproc, streams]
import ../core/context_types
import ../../core/security
import ../../runtime/trace
import ./view_builder
import ./context_window
import ../../assistant/project_workspace_policy

type
  ContextToolDeterminism* = enum
    ctdPureDeterministic,
    ctdImpureDeterministic,
    ctdLLMBased,
    ctdExternal

  ContextToolEffect* = enum
    cteReadFile,
    cteReadProject,
    cteReadGit,
    cteExecProcess,
    cteWriteFile,
    cteNetwork,
    cteMemoryWrite

  ContextToolStatus* = enum
    ctsOk,
    ctsDenied,
    ctsNotFound,
    ctsInvalidArgs,
    ctsFailed,
    ctsTimeout,
    ctsPartial

  ContextToolSpec* = object
    name*: string
    description*: string
    determinism*: ContextToolDeterminism
    effects*: set[ContextToolEffect]
    returnsView*: bool
    allowedByDefault*: bool
    requiresApproval*: bool

  ContextToolCall* = object
    id*: string
    toolName*: string
    args*: Table[string, string]
    reason*: string

  ContextToolResult* = object
    callId*: string
    toolName*: string
    status*: ContextToolStatus
    content*: string
    producedViews*: seq[ContextView]
    addedViewIds*: seq[string]
    warnings*: seq[string]
    error*: string
    exitCode*: Option[int]
    durationMs*: int
    timedOut*: bool
    truncated*: bool

  LazyToolHarness* = object
    specs*: Table[string, ContextToolSpec]
    calls*: seq[ContextToolCall]
    results*: seq[ContextToolResult]

proc initLazyToolHarness*(): LazyToolHarness =
  LazyToolHarness(
    specs: initTable[string, ContextToolSpec](),
    calls: @[],
    results: @[]
  )

proc registerTool*(harness: var LazyToolHarness, spec: ContextToolSpec) =
  harness.specs[spec.name] = spec

proc registerDefaultTools*(harness: var LazyToolHarness) =
  harness.registerTool(ContextToolSpec(
    name: "list_project",
    description: "Lists all files in the project directory.",
    determinism: ctdPureDeterministic,
    effects: {cteReadProject},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "read_raw",
    description: "Reads the entire content of a file.",
    determinism: ctdPureDeterministic,
    effects: {cteReadFile},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "read_raw_range",
    description: "Reads a specific line range from a file.",
    determinism: ctdPureDeterministic,
    effects: {cteReadFile},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "read_skeleton",
    description: "Extracts structural declarations of a file.",
    determinism: ctdPureDeterministic,
    effects: {cteReadFile},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "read_symbols",
    description: "Extracts a list of symbols from a file.",
    determinism: ctdPureDeterministic,
    effects: {cteReadFile},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "grep_text",
    description: "Searches for a text pattern in a file.",
    determinism: ctdPureDeterministic,
    effects: {cteReadFile},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "grep_errors",
    description: "Searches for common error patterns.",
    determinism: ctdPureDeterministic,
    effects: {cteReadFile},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "read_diff",
    description: "Reads git diff output.",
    determinism: ctdImpureDeterministic,
    effects: {cteReadGit},
    returnsView: true,
    allowedByDefault: true,
    requiresApproval: false
  ))
  harness.registerTool(ContextToolSpec(
    name: "run_tests",
    description: "Runs tests in a controlled manner.",
    determinism: ctdImpureDeterministic,
    effects: {cteExecProcess},
    returnsView: true,
    allowedByDefault: false,
    requiresApproval: true
  ))

proc isAllowed(policy: ContextPolicy, spec: ContextToolSpec): bool =
  if cteWriteFile in spec.effects and not policy.allowWrite: return false
  if cteExecProcess in spec.effects and not policy.allowExec: return false
  if cteReadGit in spec.effects and not policy.allowGitRead: return false
  if cteNetwork in spec.effects and not policy.allowNetwork: return false
  return true

proc buildGrepView(path: string, pattern: string): ContextView =
  let content = readFile(path)
  var lines = content.splitLines()
  var extracted = newSeq[string]()
  
  for i, l in lines:
    let lineNum = i + 1
    if pattern in l:
      extracted.add($lineNum & ": " & l)
      
  let extractedStr = extracted.join("\n")
  let prov = Provenance(
    sources: @[SourceRef(path: path, contentHash: contentHash($secureHash(content)))],
    generatedBy: "ViewBuilder.Grep",
    generatedAt: now()
  )
  let locator = ViewLocator(
    kind: vlReadRaw,
    toolName: "read_raw",
    args: {"path": path}.toTable(),
    reason: "Fallback to raw file"
  )
  
  result = ContextView(
    id: "grep_" & path,
    kind: cvRegexGrep,
    sourceUri: some(path),
    content: extractedStr,
    lossiness: lsExtractive,
    tokenEstimate: max(1, extractedStr.len div 4),
    provenance: prov,
    locator: some(locator),
    warnings: @[]
  )

proc runToolCmd(cmd: string, args: seq[string], timeoutMs: int, maxChars: int): tuple[exitCode: int, outStr: string, timedOut: bool, truncated: bool, durationMs: int] =
  let t0 = epochTime()
  var p: Process
  try:
    p = startProcess(cmd, args=args, options={poUsePath, poStdErrToStdOut})
  except Exception as e:
    return (-1, "Failed to start process: " & e.msg, false, false, int((epochTime() - t0) * 1000))
    
  let ec = p.waitForExit(timeoutMs)
  var timedOut = false
  if ec == -1 or ec == 137 or ec == 9:
    timedOut = true
    
  var outStr = ""
  if not timedOut:
    try:
      outStr = p.outputStream.readAll()
    except CatchableError as e:
      traceError("lazy_harness", "output_read: " & e.msg)
  else:
    outStr = "[PROCESS TIMED OUT AND WAS TERMINATED]"
  
  var truncated = false
  if outStr.len > maxChars:
    outStr = outStr[0 ..< maxChars] & "\n[TRUNCATED]"
    truncated = true
    
  p.close()
  return ((if timedOut: -1 else: ec), outStr, timedOut, truncated, int((epochTime() - t0) * 1000))

proc runTool*(harness: var LazyToolHarness, cw: var ContextWindow, call: ContextToolCall): ContextToolResult =
  var res = ContextToolResult(
    callId: call.id,
    toolName: call.toolName,
    status: ctsOk,
    content: "",
    producedViews: @[],
    addedViewIds: @[],
    warnings: @[],
    error: "",
    exitCode: none(int),
    durationMs: 0,
    timedOut: false,
    truncated: false
  )
  
  if not harness.specs.hasKey(call.toolName):
    res.status = ctsNotFound
    res.error = "Tool not found."
    return res
    
  let spec = harness.specs[call.toolName]
  if not isAllowed(cw.policy, spec):
    res.status = ctsDenied
    res.error = "Tool execution denied by ContextPolicy."
    return res
    
  let gv = initGenericValidator()
  for k, v in call.args:
    if k == "path" or k == "root":
      if containsPathTraversal(v):
        res.status = ctsDenied
        res.error = "Path traversal detecté: " & v
        return res
      if gv.isForbiddenPath(v):
        res.status = ctsDenied
        res.error = "Accès à un chemin interdit: " & v
        return res
        
      if cw.policy.projectBoundary.isSome:
        let dec = validateProjectToolPath(cw.policy.projectBoundary.get(), v)
        if dec.kind != ppdAllow:
          res.status = ctsDenied
          res.error = "Project boundary violation: " & dec.reason
          return res

  harness.calls.add(call)

  try:
    var view: ContextView
    var hasView = true
    
    case call.toolName:
      of "list_project":
        if not call.args.hasKey("root"):
          res.status = ctsInvalidArgs; res.error = "Missing 'root' argument."; return res
        view = buildTreeView(call.args["root"])
        
      of "read_raw":
        if not call.args.hasKey("path"):
          res.status = ctsInvalidArgs; res.error = "Missing 'path' argument."; return res
        view = buildRawView(call.args["path"])
        
      of "read_raw_range":
        if not call.args.hasKey("path") or not call.args.hasKey("lineStart") or not call.args.hasKey("lineEnd"):
          res.status = ctsInvalidArgs; res.error = "Missing arguments."; return res
        let ls = parseInt(call.args["lineStart"])
        let le = parseInt(call.args["lineEnd"])
        view = buildRawRangeView(call.args["path"], ls, le)
        
      of "read_skeleton":
        if not call.args.hasKey("path"):
          res.status = ctsInvalidArgs; res.error = "Missing 'path' argument."; return res
        view = buildSkeletonView(call.args["path"])
        
      of "read_symbols":
        if not call.args.hasKey("path"):
          res.status = ctsInvalidArgs; res.error = "Missing 'path' argument."; return res
        view = buildSymbolsView(call.args["path"])
        
      of "grep_text":
        if not call.args.hasKey("path") or not call.args.hasKey("pattern"):
          res.status = ctsInvalidArgs; res.error = "Missing arguments."; return res
        view = buildGrepView(call.args["path"], call.args["pattern"])
        
      of "grep_errors":
        if not call.args.hasKey("path"):
          res.status = ctsInvalidArgs; res.error = "Missing 'path' argument."; return res
        view = buildGrepView(call.args["path"], "error")
        
      of "read_diff":
        let timeout = call.args.getOrDefault("timeoutMs", "10000").parseInt()
        let maxChars = call.args.getOrDefault("maxOutputChars", "50000").parseInt()
        var args = @["diff"]
        if call.args.hasKey("path"): args.add("--"); args.add(call.args["path"])
        
        let cmdRes = runToolCmd("git", args, timeout, maxChars)
        res.exitCode = some(cmdRes.exitCode)
        res.durationMs = cmdRes.durationMs
        res.timedOut = cmdRes.timedOut
        res.truncated = cmdRes.truncated
        
        var diffContent = "# Git diff\n# command: git " & args.join(" ") & "\n"
        diffContent &= "# exitCode: " & $cmdRes.exitCode & "\n"
        diffContent &= "# truncated: " & $cmdRes.truncated & "\n\n"
        diffContent &= cmdRes.outStr
        
        let prov = Provenance(
          sources: @[SourceRef(path: "git://diff", contentHash: contentHash($secureHash(diffContent)))],
          generatedBy: "ViewBuilder.Diff",
          generatedAt: now()
        )
        let locator = ViewLocator(kind: vlReadDiff, toolName: "read_diff", args: call.args, reason: "Refresh diff")
        view = ContextView(
          id: "diff_" & $toUnix(getTime()),
          kind: cvDiff,
          sourceUri: some("git://diff"),
          content: diffContent,
          lossiness: if cmdRes.truncated: lsExtractive else: lsNone,
          tokenEstimate: max(1, diffContent.len div 4),
          provenance: prov,
          locator: some(locator),
          warnings: if cmdRes.truncated: @["Diff output was truncated"] else: @[]
        )
        if cmdRes.truncated: res.warnings.add("Diff output truncated")
        
      of "run_tests":
        let mode = call.args.getOrDefault("mode", "")
        let path = call.args.getOrDefault("path", "")
        if mode == "":
          res.status = ctsInvalidArgs; res.error = "Missing 'mode' argument (e.g. nim_file)."; return res
          
        var cmd = ""
        var args: seq[string] = @[]
        if mode == "nim_file":
          if not path.startsWith("tests/") or not path.endsWith(".nim") or path.contains(";") or path.contains("`") or path.contains("$"):
            res.status = ctsInvalidArgs; res.error = "Invalid path for nim_file test mode. Must be under tests/ and end in .nim."; return res
          cmd = "nim"
          args = @["c", "-r", path]
        elif mode == "nimble_test":
          cmd = "nimble"
          args = @["test"]
        else:
          res.status = ctsInvalidArgs; res.error = "Invalid mode."; return res
          
        let timeout = call.args.getOrDefault("timeoutMs", "15000").parseInt()
        let maxChars = call.args.getOrDefault("maxOutputChars", "50000").parseInt()
        
        let cmdRes = runToolCmd(cmd, args, timeout, maxChars)
        res.exitCode = some(cmdRes.exitCode)
        res.durationMs = cmdRes.durationMs
        res.timedOut = cmdRes.timedOut
        res.truncated = cmdRes.truncated
        if cmdRes.timedOut: res.status = ctsTimeout
        
        var outContent = "# Test Output\n# command: " & cmd & " " & args.join(" ") & "\n"
        outContent &= "# exitCode: " & $cmdRes.exitCode & "\n"
        outContent &= "# timedOut: " & $cmdRes.timedOut & "\n"
        outContent &= "# truncated: " & $cmdRes.truncated & "\n\n"
        outContent &= cmdRes.outStr
        
        let prov = Provenance(
          sources: @[SourceRef(path: "command://run_tests", contentHash: contentHash($secureHash(outContent)))],
          generatedBy: "ViewBuilder.TestOutput",
          generatedAt: now()
        )
        let locator = ViewLocator(kind: vlExternal, toolName: "run_tests", args: call.args, reason: "Re-run tests")
        view = ContextView(
          id: "tests_" & $toUnix(getTime()),
          kind: cvTestOutput,
          sourceUri: some("command://run_tests"),
          content: outContent,
          lossiness: if cmdRes.truncated: lsExtractive else: lsNone,
          tokenEstimate: max(1, outContent.len div 4),
          provenance: prov,
          locator: some(locator),
          warnings: if cmdRes.truncated: @["Test output was truncated"] else: @[]
        )
        if cmdRes.truncated: res.warnings.add("Test output truncated")
        
      else:
        res.status = ctsFailed
        res.error = "Tool handler not implemented."
        return res

    if hasView:
      res.producedViews.add(view)
      if view.warnings.len > 0:
        for w in view.warnings: res.warnings.add(w)
      let addRes = cw.addView(view)
      if addRes.warnings.len > 0:
        for w in addRes.warnings: res.warnings.add(w)
        
      if addRes.status in {avAdded, avTooLargeButPinned}:
        res.addedViewIds.add(addRes.viewId)
        res.content = "View successfully created and added to ContextWindow."
      elif addRes.status == avAlreadyPresent:
        res.addedViewIds.add(addRes.viewId)
        res.content = "View already present in ContextWindow. Access count incremented."
      else:
        res.warnings.add("View could not be added to context window: " & $addRes.status)

  except Exception as e:
    res.status = ctsFailed
    res.error = "Exception executing tool: " & e.msg

  harness.results.add(res)
  return res
