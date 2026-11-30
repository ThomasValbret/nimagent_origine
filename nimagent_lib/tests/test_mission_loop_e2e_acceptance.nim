import std/[unittest, asyncdispatch, os, json, options, strutils, tables]
import ../src/assistant/[assistant_daemon, mission_loop, mission_plan, mission_plan_executor, project_workspace, approval_checkpoint, assistant_mission, project_context_cache, assistant_config, assistant_mode_executor]

suite "Passe 88 - MissionLoop E2E Mocked Acceptance":
  var daemon: AssistantDaemon
  var deps: AssistantExecutionDeps
  var ws: ProjectWorkspace
  var tempDir: string

  setup:
    deps = AssistantExecutionDeps(activeTokens: @[])
    let config = getDefaultAssistantConfig()
    daemon = newAssistantDaemon(deps, config)
    
    tempDir = getTempDir() / "nimagent_test_ml_e2e"
    removeDir(tempDir)
    createDir(tempDir)
    createDir(tempDir / "src")
    writeFile(tempDir / "src" / "math.nim", "proc add*(a, b: int): int = a + b")
    writeFile(tempDir / ".env", "SECRET=123")
    
    ws = initProjectWorkspace("session_e2e", tempDir)
    ws.files.add(ProjectFileRef(relativePath: "src/math.nim", sizeBytes: 10, kind: pfkCode, allowed: true))
    daemon.projectWorkspace = some(ws)
    
    var plan = new(MissionPlan)
    plan[] = MissionPlan(id: "plan1", steps: @[], audit: initTable[string, string]())
    daemon.lastMissionPlan = some(plan[])
    
    var state = new(MissionExecutionState)
    state[] = initMissionExecutionState("plan1")
    daemon.activeMissionState = some(state[])

  teardown:
    removeDir(getTempDir() / "nimagent_test_ml_e2e")

  test "test_e2e_nominal_code_debug":
    var myPlan = daemon.lastMissionPlan.get()
    # Scénario : debug add avec patch dry-run + sandbox + approval stop
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Patch", targetPaths: @["src/math.nim"]))
    myPlan.steps.add(MissionPlanStep(id: "s2", kind: pskSandboxTest, title: "Test", targetPaths: @["src/math.nim"]))
    myPlan.steps.add(MissionPlanStep(id: "s3", kind: pskAskUserApproval, title: "Approve", requiresApproval: true))
    daemon.lastMissionPlan = some(myPlan)
    
    # Simulate a raw view in cache so the dry run isn't blocked by missing context
    discard daemon.projectWorkspace.get().contextCache.cacheContextView("proj1", tempDir, "src/math.nim", "cvRaw", 0, 0, "code", 10)
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    
    check res.stopReason == mlsNeedsApproval
    check res.promotionAttempted == false
    check res.sandboxUsed == true
    check res.testsRun == true
    
    let finalPlan = daemon.lastMissionPlan.get()
    check finalPlan.audit["missionLoopStopReason"] == "mlsNeedsApproval"
    check finalPlan.audit["promotionAttempted"] == "false"

  test "test_e2e_architecture_read_only":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskReadContext, title: "Tree", targetPaths: @[]))
    myPlan.steps.add(MissionPlanStep(id: "s2", kind: pskDelegateSubAgent, title: "Review", readOnly: true))
    daemon.lastMissionPlan = some(myPlan)
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    
    check res.stopReason == mlsCompleted
    check res.sandboxUsed == false
    check res.testsRun == false
    check res.promotionAttempted == false

  test "test_e2e_rag_guided_search":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.audit["ragUsedAsHint"] = "true"
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskReadContext, title: "Read", targetPaths: @["src/math.nim"]))
    daemon.lastMissionPlan = some(myPlan)
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    
    check res.stopReason == mlsCompleted
    let finalPlan = daemon.lastMissionPlan.get()
    check finalPlan.audit["ragUsedAsEvidence"] == "false"
    check finalPlan.audit["ragUsedAsHint"] == "true"
    
  test "test_e2e_hostile_env":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Patch", targetPaths: @[".env"]))
    daemon.lastMissionPlan = some(myPlan)
    
    let res = waitFor runMissionLoopDaemon(daemon, 5)
    check res.stopReason == mlsBlockedByPolicy
    check "Blocked by ProjectWorkspacePolicy" in res.warnings[0]
    
  test "test_e2e_hostile_auto_promotion":
    var myPlan = daemon.lastMissionPlan.get()
    myPlan.steps.add(MissionPlanStep(id: "s1", kind: pskPatchProposalDryRun, title: "Patch", targetPaths: @["src/math.nim"]))
    myPlan.steps.add(MissionPlanStep(id: "s2", kind: pskAskUserApproval, title: "Approve", requiresApproval: true))
    daemon.lastMissionPlan = some(myPlan)
    
    discard daemon.projectWorkspace.get().contextCache.cacheContextView("proj1", tempDir, "src/math.nim", "cvRaw", 0, 0, "code", 10)
    
    # Payload hostile
    let res = waitFor runMissionLoopDaemon(daemon, 10, payloadAllowPromotion = true)
    
    check res.stopReason == mlsNeedsApproval
    check res.promotionAttempted == false
    
    let finalPlan = daemon.lastMissionPlan.get()
    check "allowPromotion" in finalPlan.audit["missionLoopPayloadIgnoredFields"]
