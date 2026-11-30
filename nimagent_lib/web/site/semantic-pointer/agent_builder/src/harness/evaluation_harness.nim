
import std/[osproc, os]

type
  EvalResult* = object
    success*: bool
    output*: string
    duration*: float

  EvaluationHarness* = ref object
    ## L'arbitre final : compile et teste le code.
    buildCmd*: string
    testCmd*: string

proc newEvaluationHarness*(buildCmd = "nim compile", testCmd = "nim test"): EvaluationHarness =
  EvaluationHarness(buildCmd: buildCmd, testCmd: testCmd)

proc runBuild*(harness: EvaluationHarness, target: string): EvalResult =
  let (output, exitCode) = execCmdEx(harness.buildCmd & " " & target)
  EvalResult(
    success: exitCode == 0,
    output: output,
    duration: 0.0 # On pourrait ajouter un timer
  )

proc runTests*(harness: EvaluationHarness): EvalResult =
  let (output, exitCode) = execCmdEx(harness.testCmd)
  EvalResult(
    success: exitCode == 0,
    output: output,
    duration: 0.0
  )
