import std/[asyncdispatch, os, json, options, times, strutils]
import ../assistant/[assistant_daemon, assistant_session_manager, assistant_config, project_workspace, project_ingestion, final_promotion_gate, promotion_observability, approval_checkpoint, project_workspace_policy, assistant_mode_executor]
import ../contextual_safety_runtime/patch/[patch_proposal, patch_sandbox, promotion_plan, patch_types, promote_patch]
import ../contextual_safety_runtime/reflection/action_types

proc runDemo() {.async.} =
  echo "=== Full Project Debug Flow Demo ==="
  
  # Setup Mock Project
  let demoDir = getTempDir() / "demo_full_debug"
  removeDir(demoDir)
  createDir(demoDir / "src")
  writeFile(demoDir / "src/math.nim", "proc add*(a, b: int): int =\n  a - b\n")
  
  # 1. Init Daemon & Workspace
  let deps = AssistantExecutionDeps()
  let daemon = newAssistantDaemon(deps, getDefaultAssistantConfig())
  var ws = initProjectWorkspace("test_session", demoDir)
  scanProjectWorkspace(ws)
  daemon.projectWorkspace = some(ws)
  
  echo "[1] Workspace attached. Target: src/math.nim"
  
  # Simulate Planner & Patch Proposal
  let proposal = PatchProposal(
    id: "patch_demo_1",
    hunks: @[PatchHunk(
      targetPath: demoDir / "src/math.nim",
      oldContent: "proc add*(a, b: int): int =\n  a - b\n",
      newContent: "proc add*(a, b: int): int =\n  a + b\n"
    )]
  )
  echo "[2] PatchProposal created."
  
  # Simulate Sandbox & Tests
  let review = PatchReviewResult(decision: prdAcceptForProposal, validation: PatchValidationResult(status: ppsValidated, gate: ActionGateResult(decision: agAllow)))
  let applyRes = SandboxPatchApplyResult(status: spasApplied, changedPaths: @[demoDir / "src/math.nim"])
  let testRes = SandboxTestReport(status: stsPassed, changedPaths: @[demoDir / "src/math.nim"])
  echo "[3] Sandbox Apply & Tests Passed."
  
  # Promotion Plan
  let mathHash = promotion_plan.computeFileHash(demoDir / "src/math.nim")
  let plan = PromotionPlan(
    decision: pdNeedsApproval,
    files: @[FilePromotionEntry(
      relativePath: "src/math.nim",
      workspacePath: demoDir / "src/math.nim",
      sandboxPath: demoDir / "src/math.nim",
      expectedBaseHash: mathHash,
      currentWorkspaceHash: mathHash,
      sandboxPatchedHash: mathHash,
      workspaceMatchesBase: true
    )],
    requiresHumanApproval: true
  )
  echo "[4] PromotionPlan is ready. Requires Human Approval."
  
  daemon.pendingPromotion = some(PendingPromotionContext(
    proposal: proposal,
    review: review,
    applyRes: applyRes,
    testRes: testRes,
    plan: plan
  ))
  
  # Human Approval Simulation
  var req = ApprovalRequest(id: "app_demo_1", kind: akPromotePatch, allowedAction: "promotePatch", expiresAt: epochTime() + 3600.0)
  let token = approveRequest(req)
  daemon.activeTokens.add(token)
  echo "[5] Human Approval Granted. Token generated."
  
  # Final Promotion Gate
  let policy = ProjectWorkspacePolicy(workspace: ws)
  let finalGate = evaluateFinalPromotion(some(token), "mission_demo", "promotePatch", proposal, plan, review, applyRes, testRes, policy, ws)
  
  echo "[6] FinalPromotionGate Evaluated. Decision: ", finalGate.decision
  if finalGate.allowed:
    echo "[7] Promotion Allowed! Proceeding to patch real files..."
    let promoResult = promoteSandboxPatch(plan, demoDir, true, true)
    echo "    - Status: ", promoResult.status
    echo "    - Backups Created: ", promoResult.backups.len > 0
    
    # Consume Token
    daemon.activeTokens[0].consumed = true
    
    let report = generatePromotionReport(finalGate, plan, true, promoResult.backups.len > 0, true)
    daemon.lastPromotionReport = some(report)
    
    echo "[8] Promotion Report Generated. Token consumed."
    echo "    - Final File Content: ", readFile(demoDir / "src/math.nim").replace("\n", "\\n")
  else:
    echo "[7] Promotion Denied: ", finalGate.reasons.join(", ")

when isMainModule:
  waitFor runDemo()
