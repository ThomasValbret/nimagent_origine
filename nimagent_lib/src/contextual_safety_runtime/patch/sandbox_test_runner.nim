import std/[os, osproc, times, strutils, options, streams]
import ./patch_types
import ./patch_sandbox
import ../core/context_types
import ../../core/security
import ../../runtime/trace

proc truncateOutput(text: string, maxLen: int = 10000): (string, bool) =
  if text.len > maxLen:
    return (text[0 ..< maxLen], true)
  return (text, false)

proc runExpectedTestsInSandbox*(
  sandbox: PatchSandbox,
  applyResult: SandboxPatchApplyResult,
  plan: ExpectedTestPlan,
  policy: ContextPolicy
): SandboxTestReport =
  var report = SandboxTestReport(
    status: stsPassed,
    runs: @[],
    changedPaths: applyResult.changedPaths,
    sandboxPath: sandbox.sandboxPath,
    warnings: @[],
    error: ""
  )
  
  if not policy.allowExec:
    report.status = stsDenied
    report.error = "Policy denies test execution."
    return report
    
  if applyResult.status != spasApplied:
    report.status = stsInvalidPlan
    report.error = "Patch was not successfully applied to sandbox."
    return report

  let gv = initGenericValidator()
  
  for test in plan.tests:
    var run = SandboxTestRun(
      testName: test.path,
      commandPreview: test.commandPreview,
      exitCode: -1,
      durationMs: 0,
      stdoutExcerpt: "",
      stderrExcerpt: "",
      timedOut: false,
      truncated: false,
      status: stsFailed,
      warnings: @[]
    )
    
    if test.kind notin {etkNimFile, etkNimbleTest}:
      run.status = stsSkipped
      run.warnings.add("Test kind not allowed for execution: " & $test.kind)
      report.runs.add(run)
      report.status = stsFailed
      continue
      
    if gv.isForbiddenPath(test.path) or containsPathTraversal(test.path):
      run.status = stsDenied
      run.warnings.add("Test path rejected by security validator.")
      report.runs.add(run)
      report.status = stsFailed
      continue

    let timeoutMs = 30_000
    let startT = cpuTime()
    
    var cmd = ""
    var args: seq[string] = @[]
    
    if test.kind == etkNimFile:
      cmd = "nim"
      args = @["c", "-r", test.path]
    elif test.kind == etkNimbleTest:
      cmd = "nimble"
      args = @["test"]
      
    try:
      let p = startProcess(cmd, args = args, workingDir = sandbox.sandboxPath, options = {poUsePath})
      let exitCode = waitForExit(p, timeoutMs)
      
      if exitCode == -1:
        run.timedOut = true
        run.status = stsTimeout
        p.kill()
        let killExit = waitForExit(p)
        if killExit != 0:
          traceError("sandbox_test_runner", "waitForExit after kill returned: " & $killExit)
      else:
        run.exitCode = exitCode
        if exitCode == 0:
          run.status = stsPassed
        else:
          run.status = stsFailed
      
      let outText = p.outputStream().readAll()
      let errText = p.errorStream().readAll()
      p.close()
      
      let (truncOut, isTruncOut) = truncateOutput(outText)
      let (truncErr, isTruncErr) = truncateOutput(errText)
      
      run.stdoutExcerpt = truncOut
      run.stderrExcerpt = truncErr
      run.truncated = isTruncOut or isTruncErr
      
      if run.truncated:
        run.warnings.add("Output was truncated due to size limits.")
        
      let endT = cpuTime()
      run.durationMs = int((endT - startT) * 1000)
          
    except Exception as e:
      run.status = stsRunnerError
      run.warnings.add("Runner error: " & e.msg)
      
    report.runs.add(run)
    if run.status != stsPassed:
      report.status = stsFailed
      
  return report
