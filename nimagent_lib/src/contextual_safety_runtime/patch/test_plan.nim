import std/[strutils, options]
import ./patch_types
import ../router/intent_router
import ../core/context_types

proc buildExpectedTestPlan*(
  proposal: PatchProposal,
  profile: TaskProfile,
  policy: ContextPolicy
): ExpectedTestPlan =
  var tests: seq[ExpectedTest] = @[]
  
  for et in proposal.expectedTests:
    var kind = etkUnknown
    if et.endsWith(".nim"):
      kind = etkNimFile
    elif et == "nimble test":
      kind = etkNimbleTest
      
    tests.add(ExpectedTest(
      kind: kind,
      path: et,
      commandPreview: if kind == etkNimbleTest: "nimble test" else: "nim c -r " & et,
      reason: "Requested by patch proposal",
      required: true
    ))
    
  var plan = ExpectedTestPlan(
    tests: tests,
    canRunAutomatically: policy.allowExec,
    requiresExecPermission: tests.len > 0,
    warnings: @[]
  )
  
  if profile.primaryKind in {tkCode, tkDebug, tkRefactor} and tests.len == 0:
    plan.warnings.add("Expected tests are missing for code modification task.")
    
  return plan
