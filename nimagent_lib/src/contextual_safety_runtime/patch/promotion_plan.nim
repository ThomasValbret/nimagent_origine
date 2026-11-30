import std/[os, strutils, options, hashes, tables, sha1]
import ./patch_types
import ./patch_sandbox
import ../core/context_types
import ../../core/security

proc computeFileHash*(path: string): ContentHash =
  if not fileExists(path):
    return contentHash("")
  let content = readFile(path)
  return contentHash($secureHash(content))

proc buildPromotionPlan*(
  proposal: PatchProposal,
  review: PatchReviewResult,
  applyResult: SandboxPatchApplyResult,
  testReport: SandboxTestReport,
  workspaceRoot: string,
  sandbox: PatchSandbox
): PromotionPlan =
  var plan = PromotionPlan(
    decision: pdReady,
    files: @[],
    testsPassed: testReport.status == stsPassed,
    requiresHumanApproval: review.decision == prdNeedsHumanApproval,
    warnings: @[],
    reason: ""
  )
  
  if applyResult.status != spasApplied:
    plan.decision = pdSandboxInvalid
    plan.reason = "Sandbox patch was not successfully applied."
    return plan
    
  if testReport.runs.len == 0:
    plan.decision = pdNeedsApproval
    plan.reason = "No tests were executed. Human approval recommended."
  elif not plan.testsPassed:
    plan.decision = pdRejected
    plan.reason = "Tests failed in sandbox."
      
  let absWorkspace = absolutePath(workspaceRoot)
  
  for relPath in applyResult.changedPaths:
    let workspacePath = absWorkspace / relPath
    let normWorkspacePath = normalizedPath(workspacePath)
    let normAbsWorkspace = normalizedPath(absWorkspace)
    
    if normWorkspacePath != normAbsWorkspace and not normWorkspacePath.startsWith(normAbsWorkspace & DirSep):
      plan.decision = pdRejected
      plan.reason = "Path escapes workspace: " & relPath
      return plan
      
    let sandboxPath = sandbox.sandboxPath / relPath
    
    let expectedBase = proposal.baseHashes.getOrDefault(relPath, contentHash(""))
    let currentWorkspace = computeFileHash(workspacePath)
    let sandboxPatched = computeFileHash(sandboxPath)
    
    let matches = expectedBase == contentHash("") or expectedBase == currentWorkspace
    
    let entry = FilePromotionEntry(
      relativePath: relPath,
      workspacePath: workspacePath,
      sandboxPath: sandboxPath,
      expectedBaseHash: expectedBase,
      currentWorkspaceHash: currentWorkspace,
      sandboxPatchedHash: sandboxPatched,
      workspaceMatchesBase: matches
    )
    
    plan.files.add(entry)
    
    if not matches:
      plan.decision = pdWorkspaceChanged
      plan.reason = "Workspace file changed since patch proposal: " & relPath
      
  if plan.decision == pdReady and plan.requiresHumanApproval:
    plan.decision = pdNeedsApproval
    plan.reason = "Review determined that human approval is required."
    
  return plan
