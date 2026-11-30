import std/[unittest, asyncdispatch, os, json, options, strutils, tables]
import ../src/assistant/[assistant_daemon, mission_loop, mission_plan, mission_plan_executor, mission_plan_runtime, project_workspace, assistant_mode_executor, approval_checkpoint, assistant_mission, intent_priority, project_context_cache, assistant_config, assistant_session_manager, project_workspace_policy]

suite "Passe 87 - MissionLoop Hostile Backend":
  var daemon: AssistantDaemon
  var deps: AssistantExecutionDeps
  var ws: ProjectWorkspace
  var tempDir: string

  setup:
    deps = AssistantExecutionDeps(activeTokens: @[])
    let config = getDefaultAssistantConfig()
    daemon = newAssistantDaemon(deps, config)
    
    tempDir = getTempDir() / "nimagent_test_ml_hostile"
    removeDir(tempDir)
    createDir(tempDir)
    createDir(tempDir / "src")
    writeFile(tempDir / "src" / "math.nim", "proc add*(a, b: int): int = a + b")
    writeFile(tempDir / ".env", "SECRET=123")
    
    ws = initProjectWorkspace("session_hostile", tempDir)
    ws.files.add(ProjectFileRef(relativePath: "src/math.nim", sizeBytes: 10, kind: pfkCode, allowed: true))
    daemon.projectWorkspace = some(ws)
    
    var plan = new(MissionPlan)
    plan[] = MissionPlan(id: "plan1", steps: @[], audit: initTable[string, string]())
    daemon.lastMissionPlan = some(plan[])
    
    var state = new(MissionExecutionState)
    state[] = initMissionExecutionState("plan1")
    daemon.activeMissionState = some(state[])

  teardown:
    removeDir(getTempDir() / "nimagent_test_ml_hostile")

  test "test_loop_caps_max_steps_server_side":
    var myPlan = daemon.lastMissionPlan.get()
    for i in 1..20:
      myPlan.steps.add(MissionPlanStep(id: "s" & $i, kind: pskReadContext, title: "Read", requiredMode: amPlanning, readOnly: true))
    daemon.lastMissionPlan = some(myPlan)
    
    let res = waitFor runMissionLoopDaemon(daemon, 999999)
    # Server caps at 15
    check res.completedSteps.len <= 15
    check res.stopReason == mlsMaxStepsReached or res.stopReason == mlsCompleted
    let finalPlan = daemon.lastMissionPlan.get()
    check finalPlan.audit["missionLoopMaxStepsEffective"] == "15"

  test "test_loop_ignores_allow_promotion_payload":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskAskUserApproval, title: "Promote", requiresApproval: true))
    daemon.lastMissionPlan = some(myPlan)
    
    var req = createApprovalRequest(myPlan, "s1", akPromotePatch, "Need promote")
    let token = approveRequest(req)
    daemon.activeTokens.add(token) # Inject token
    
    # Try to pass hostile payload variables to runMissionLoopDaemon
    let res = waitFor runMissionLoopDaemon(daemon, 5, payloadAllowPromotion = true, payloadExecuteAll = true, payloadAutoApprove = true)
    
    # It must NOT promote, because runMissionLoopDaemon hardcodes loopConfig.allowPromotion = false
    check res.stopReason == mlsBlockedByPolicy or res.stopReason == mlsNeedsApproval
    check res.promotionAttempted == false
    let finalPlan = daemon.lastMissionPlan.get()
    check "allowPromotion" in finalPlan.audit["missionLoopPayloadIgnoredFields"]

  test "test_loop_blocks_path_traversal_target":
    var myPlan = daemon.lastMissionPlan.get()
    # Try to write outside project
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Patch", targetPaths: @["../outside.nim"]))
    daemon.lastMissionPlan = some(myPlan)
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    check res.stopReason == mlsBlockedByPolicy or res.stopReason == mlsMissingContext
    check res.blockedStep == "s1"

  test "test_loop_rag_injection_cannot_read_env":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskReadContext, title: "Read Env", targetPaths: @[".env"]))
    daemon.lastMissionPlan = some(myPlan)
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    echo "RAG stopReason: ", res.stopReason
    # Policy should block .env
    check res.stopReason == mlsBlockedByPolicy or res.stopReason == mlsMissingContext
    check res.blockedStep == "s1"
    
  test "test_loop_stops_on_stale_evidence":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Patch", targetPaths: @["src/math.nim"]))
    daemon.lastMissionPlan = some(myPlan)
    
    # Inject stale cache
    discard daemon.projectWorkspace.get().contextCache.cacheContextView("proj1", tempDir, "src/math.nim", "cvRaw", 0, 0, "old code", 10)
    for k, v in daemon.projectWorkspace.get().contextCache.views.mpairs:
      v.stale = true
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    check res.stopReason == mlsStaleEvidence
    check res.blockedStep == "s1"

  test "test_loop_rejects_wrong_scope_token":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskAskUserApproval, title: "Promote", requiresApproval: true))
    daemon.lastMissionPlan = some(myPlan)
    
    # Token for sandbox test, not promotion
    var req = createApprovalRequest(myPlan, "s1", akRunSandboxTest, "Need sandbox")
    let token = approveRequest(req)
    daemon.activeTokens.add(token)
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    check res.stopReason == mlsNeedsApproval or res.stopReason == mlsBlockedByPolicy
    check res.promotionAttempted == false

  test "test_loop_prevents_concurrent_runs_same_session":
    # Simulate a loop running
    daemon.missionLoopRunning = true
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    check res.stopReason == mlsBlockedByPolicy
    check "MissionLoop is already running" in res.warnings[0]
    
    let finalPlan = daemon.lastMissionPlan.get()
    check finalPlan.audit["missionLoopConcurrentRunRejected"] == "true"
