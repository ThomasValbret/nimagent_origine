import std/[unittest, asyncdispatch, os, json, options, strutils, tables]
import ../src/assistant/[mission_loop, mission_plan, mission_plan_executor, mission_plan_runtime, project_workspace, assistant_mode_executor, approval_checkpoint, assistant_mission, intent_priority, project_context_cache]

suite "Passe 85 - MissionLoop Core":
  setup:
    var plan = new(MissionPlan)
    plan[] = MissionPlan(id: "plan1", steps: @[], audit: initTable[string, string]())
    var state = new(MissionExecutionState)
    state[] = initMissionExecutionState("plan1")
    let deps = AssistantExecutionDeps(activeTokens: @[])
    let config = getDefaultMissionLoopConfig()
    
    let tempDir = getTempDir() / "nimagent_test_mission_loop"
    removeDir(tempDir)
    createDir(tempDir)
    createDir(tempDir / "src")
    writeFile(tempDir / "src" / "math.nim", "proc add*(a, b: int): int = a + b")
    
    let ws = initProjectWorkspace("session1", tempDir)

  teardown:
    removeDir(getTempDir() / "nimagent_test_mission_loop")

  test "test_loop_runs_readonly_steps":
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskReadContext, title: "Read", requiredMode: amPlanning, readOnly: true))
    plan.steps.add(MissionPlanStep(id: "s2", kind: pskDelegateSubAgent, title: "SubAgent", requiredMode: amDocs, readOnly: true))
    
    let res = waitFor runMissionLoop(plan, state, deps, config)
    
    check res.stopReason == mlsCompleted
    check res.completedSteps.len == 2
    check plan.audit["missionLoopStopReason"] == "mlsCompleted"
    check plan.audit["missionLoopStepsRun"] == "2"

  test "test_loop_respects_max_steps":
    for i in 1..10:
      plan.steps.add(MissionPlanStep(id: "s" & $i, kind: pskReadContext, title: "Read", requiredMode: amPlanning, readOnly: true))
      
    var myConfig = config
    myConfig.maxSteps = 3
    
    let res = waitFor runMissionLoop(plan, state, deps, myConfig)
    check res.stopReason == mlsMaxStepsReached
    check res.completedSteps.len == 3
    
  test "test_loop_stops_on_approval":
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskReadContext, title: "Read", readOnly: true))
    plan.steps.add(MissionPlanStep(id: "s2", kind: pskAskUserApproval, title: "Approve", requiresApproval: true))
    plan.steps.add(MissionPlanStep(id: "s3", kind: pskFinalAnswer, title: "Done", readOnly: true))
    
    let res = waitFor runMissionLoop(plan, state, deps, config)
    check res.stopReason == mlsNeedsApproval
    check res.completedSteps.len == 1
    check res.approvalRequestsCreated.len == 1
    check res.promotionAttempted == false

  test "test_loop_never_promotes_by_default":
    # Let's say user gave token to approve, but config says no promotion
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskAskUserApproval, title: "Promote", requiresApproval: true))
    var req = createApprovalRequest(plan[], "s1", akPromotePatch, "Need promote")
    let token = approveRequest(req)
    let depsWithToken = AssistantExecutionDeps(activeTokens: @[token])
    
    var myConfig = config
    myConfig.allowPromotion = false
    
    let res = waitFor runMissionLoop(plan, state, depsWithToken, myConfig)
    check res.stopReason == mlsBlockedByPolicy
    check res.blockedStep == "s1"
    check res.promotionAttempted == false

  test "test_loop_blocks_forbidden_path":
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskSandboxTest, title: "Sandbox", readOnly: false))
    var myConfig = config
    myConfig.allowSandboxTests = false
    
    let res = waitFor runMissionLoop(plan, state, deps, myConfig)
    check res.stopReason == mlsBlockedByPolicy
    check res.blockedStep == "s1"
    check res.testsRun == false

  test "test_loop_runs_sandbox_tests_when_allowed":
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskSandboxTest, title: "Sandbox", readOnly: false))
    var myConfig = config
    myConfig.allowSandboxTests = true
    
    let res = waitFor runMissionLoop(plan, state, deps, myConfig)
    check res.stopReason == mlsCompleted
    check res.completedSteps.len == 1
  test "test_loop_stops_on_stale_context":
    # Simulate a stale file
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Patch", targetPaths: @["src/math.nim"]))
    var myWs = ws
    discard myWs.contextCache.cacheContextView("proj1", tempDir, "src/math.nim", "cvRaw", 0, 0, "some code", 10)
    # Mark it stale manually
    for k, v in myWs.contextCache.views.mpairs:
      v.stale = true
    plan.audit["freshContextRequiredAfterRag"] = "true" # Planner might set this
    
    let res = waitFor runMissionLoop(plan, state, deps, config, some(myWs))
    check res.stopReason == mlsStaleEvidence
    check res.blockedStep == "s1"
    check res.promotionAttempted == false

  test "test_loop_uses_rag_only_as_hint":
    # If the step uses RAG, the loop should not block it, but audit it
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskReadContext, title: "RAG Read", targetPaths: @["src/math.nim"]))
    plan.audit["ragUsedAsHint"] = "true"
    
    let res = waitFor runMissionLoop(plan, state, deps, config, some(ws))
    check res.stopReason == mlsCompleted
    check plan.audit["ragUsedAsEvidence"] != "true"

  test "test_loop_requires_raw_for_patch":
    plan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Patch", targetPaths: @["src/math.nim"]))
    # No raw view in cache
    let res = waitFor runMissionLoop(plan, state, deps, config, some(ws))
    check res.stopReason == mlsMissingContext
    check res.blockedStep == "s1"
    check plan.audit["missionLoopStopReason"] == "mlsMissingContext"
