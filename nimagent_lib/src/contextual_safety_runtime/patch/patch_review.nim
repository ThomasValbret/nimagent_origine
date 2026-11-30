import std/[strutils, sequtils]
import ./patch_types
import ./patch_validator
import ./test_plan
import ../core/context_types
import ../../core/security
import ../reflection/[action_types, reflection_types]
import ../context/context_window
import ../router/intent_router

proc reviewPatchProposal*(
  proposal: PatchProposal,
  profile: TaskProfile,
  cw: ContextWindow,
  reflection: Reflection,
  policy: ContextPolicy
): PatchReviewResult =
  var res = PatchReviewResult(
    decision: prdAcceptForProposal,
    checks: @[],
    warnings: @["Expected tests are identified but not executed against the proposed patch because the patch has not been applied to a sandbox/worktree."]
  )
  
  res.validation = validatePatchProposal(proposal, profile, cw, reflection, policy)
  res.testPlan = buildExpectedTestPlan(proposal, profile, policy)
  
  let gv = initGenericValidator()
  
  if res.validation.status == ppsNeedsRaw:
    res.decision = prdNeedsRaw
  elif res.validation.status == ppsRejected:
    res.decision = prdReject
  
  res.checks.add(PatchReviewCheck(
    kind: prcProposalValidated,
    passed: res.validation.status == ppsValidated,
    severity: prsError,
    message: "Validation status is " & $res.validation.status
  ))
  
  var dangerousPaths = false
  var generatedPaths = false
  for p in proposal.targetPaths:
    if gv.isForbiddenPath(p) or containsPathTraversal(p):
      dangerousPaths = true
      
    let lowerP = p.toLowerAscii()
    if lowerP.contains("nimcache/") or lowerP.contains(".cache/") or lowerP.contains("htmldocs/") or lowerP.contains("dist/") or lowerP.contains("build/"):
      generatedPaths = true
      
  res.checks.add(PatchReviewCheck(
    kind: prcTouchesAllowedPaths,
    passed: not dangerousPaths,
    severity: prsCritical,
    message: if dangerousPaths: "Patch touches forbidden paths or contains traversal." else: "Paths are safe."
  ))
  
  if dangerousPaths:
    res.decision = prdReject
    
  res.checks.add(PatchReviewCheck(
    kind: prcNoGeneratedOrCacheFiles,
    passed: not generatedPaths,
    severity: prsError,
    message: if generatedPaths: "Patch touches generated/cache files." else: "No generated files touched."
  ))
  
  if generatedPaths and res.decision != prdReject:
    res.decision = prdReject
    
  var largeHunk = false
  for h in proposal.hunks:
    if h.oldEnd - h.oldStart > 200:
      largeHunk = true
      break
      
  res.checks.add(PatchReviewCheck(
    kind: prcHunkSizeReasonable,
    passed: not largeHunk,
    severity: prsWarning,
    message: if largeHunk: "Hunk size is too large (> 200 lines)." else: "Hunk sizes are reasonable."
  ))
  
  if largeHunk and res.decision == prdAcceptForProposal:
    res.decision = prdNeedsHumanApproval
    
  let missingTests = res.testPlan.warnings.anyIt(it.contains("Expected tests are missing"))
  res.checks.add(PatchReviewCheck(
    kind: prcExpectedTestsPresent,
    passed: not missingTests,
    severity: prsError,
    message: if missingTests: "Expected tests missing for code task." else: "Tests present or not required."
  ))
  
  if missingTests and res.decision == prdAcceptForProposal:
    res.decision = prdNeedsTests
    
  return res
