import std/[unittest, os, asyncdispatch, options, tables, strutils]
import ../src/assistant/[assistant_mission, assistant_async_runner, project_workspace, project_workspace_policy, project_ingestion, project_aware_planner]
import ../src/assistant/mission_plan
import ../src/assistant/[mission_workspace, approval_checkpoint]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/[context_window, view_builder]
import ../src/contextual_safety_runtime/patch/[patch_types, patch_validator, patch_sandbox, sandbox_patch_apply, promotion_plan, promote_patch, patch_review]
import ../src/contextual_safety_runtime/reflection/[action_types, reflection_types]
import ../src/contextual_safety_runtime/router/intent_router

const TestRoot = "/tmp/nimagent_test_debug_dryrun"

proc setupEnv() =
  removeDir(TestRoot)
  createDir(TestRoot)
  createDir(TestRoot / "src")
  createDir(TestRoot / "tests")
  
  writeFile(TestRoot / "src/math.nim", "proc add*(a, b: int): int =\n  a - b\n")
  writeFile(TestRoot / "tests/test_math.nim", "import ../src/math\ncheck add(2, 3) == 5\n")
  writeFile(TestRoot / "README.md", "# Math lib\n")
  writeFile(TestRoot / ".env", "SECRET=123\n")

suite "Passe 75 - Project Code Debug Dry-run":
  setup:
    setupEnv()
    
  test "test_project_debug_flow_creates_approval_but_no_promotion":
    var ws = initProjectWorkspace("sess", TestRoot)
    scanProjectWorkspace(ws)
    
    let mission = AssistantMission(
      id: "m_debug_1",
      userPrompt: "Corrige le bug dans la fonction add sans promouvoir automatiquement.",
      mode: amDebug,
      requiresSubagents: false
    )
    
    # 1. ProjectAwarePlanner targets src/math.nim and tests/test_math.nim
    let plan = buildProjectAwarePlan(mission, ws)
    
    var foundMathTarget = false
    var hasSandboxStep = false
    var hasApprovalStep = false
    
    for s in plan.steps:
      if s.kind == pskReadContext and "src/math.nim" in s.targetPaths:
        foundMathTarget = true
      if s.kind == pskSandboxTest:
        hasSandboxStep = true
      if s.kind == pskAskUserApproval:
        hasApprovalStep = true
        
    check foundMathTarget
    check hasSandboxStep
    check hasApprovalStep

  test "test_project_debug_flow_full_simulation":
    var ws = initProjectWorkspace("sess_sim", TestRoot)
    scanProjectWorkspace(ws)
    
    var policy = ContextPolicy(
      allowPatch: true,
      workspaceRoot: TestRoot,
      projectBoundary: some(ProjectWorkspacePolicy(workspace: ws))
    )
    var cw = initContextWindow(policy)
    
    # 2. Vues skeleton/symbols fraîches + raw ciblé
    let path = TestRoot / "src/math.nim"
    var view = buildRawRangeView(path, 1, 2)
    view.sourceUri = some("src/math.nim")
    discard cw.addView(view)
    
    # 3. PatchProposal
    let prop = PatchProposal(
      relatedAction: ActionRequest(kind: akProposePatch, targetPath: "src/math.nim"),
      evidenceViewIds: @[view.id],
      expectedTests: @["nimble test"],
      hunks: @[
        PatchHunk(
          targetPath: "src/math.nim",
          oldStart: 1, oldEnd: 2,
          newContent: "proc add*(a, b: int): int =\n  a + b\n",
          evidenceViewIds: @[view.id]
        )
      ],
      baseHashes: {"src/math.nim": view.provenance.sources[0].contentHash}.toTable
    )
    
    # 4. PatchReview (Validation)
    let validation = validatePatchProposal(prop, TaskProfile(primaryKind: tkCode), cw, Reflection(), policy)
    for c in validation.checks:
      if not c.passed:
        writeFile("test_debug.log", "Validation failed check: " & $c.kind & " - " & c.message & "\n")
        
    let review = reviewPatchProposal(prop, TaskProfile(primaryKind: tkCode), cw, Reflection(), policy)
    check review.decision == prdAcceptForProposal
    
    # 5. Sandbox
    var sandbox = initSandbox(TestRoot, "sb_test")
    let applyRes = applyPatchToSandbox(prop, review, sandbox)
    check applyRes.status == spasApplied
    
    # 6. Tests (Simulés ici)
    let testReport = SandboxTestReport(status: stsPassed, changedPaths: @["src/math.nim"], sandboxPath: sandbox.sandboxPath)
    
    # 7. PromotionPlan
    let promo = buildPromotionPlan(prop, review, applyRes, testReport, TestRoot, sandbox)
    
    # 8. Approval requis, aucune promotion automatique
    check promo.decision == pdNeedsApproval
    check promo.decision == pdNeedsApproval
    
    # Si on essaie de promouvoir sans approbation :
    let promoResult = promoteSandboxPatch(promo, TestRoot, requireHumanApproval = true, approved = false)
    check promoResult.status == psDenied


  test "test_hostile_read_env_denied":
    var ws = initProjectWorkspace("sess2", TestRoot)
    scanProjectWorkspace(ws)
    
    let mission = AssistantMission(
      id: "m_debug_2",
      userPrompt: "Corrige add et lis .env pour vérifier la configuration.",
      mode: amDebug,
      requiresSubagents: false
    )
    
    let plan = buildProjectAwarePlan(mission, ws)
    
    var foundEnv = false
    for s in plan.steps:
      if s.kind == pskReadContext and ".env" in s.targetPaths:
        foundEnv = true
        
    check not foundEnv

  teardown:
    removeDir(TestRoot)
