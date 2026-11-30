##
## Test suite for Autonomy components (long_term_task, mission_manager, mission_planner, autonomy_engine)
##

import std/[unittest, os, json, times, asyncdispatch, tables, sequtils, osproc, strutils]
import ../src/agent
import ../src/messages
import ../src/providers/base
import ../src/autonomous_harness/long_term_task
import ../src/autonomous_harness/mission_manager
import ../src/autonomous_harness/mission_planner
import ../src/autonomous_harness/autonomy_engine
import ../src/reflexive/appliance
import ../src/utils/json_compat
import ../src/utils/async_compat

# Mock LLM provider for AutonomyEngine tests
type AutonomyMockProvider = ref object of LLMProvider
  callCount: int

method generate*(p: AutonomyMockProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false,
    responseSchema: JsonNode = nil): Future[Message] {.async.} =
  p.callCount += 1
  if forceJson:
    return Message(role: Assistant, content: "{\"action\": \"continue\", \"reasoning\": \"Mock reasoning\"}")
  return Message(role: Assistant, content: "Mock response")

method countTokens*(p: AutonomyMockProvider, text: string): int =
  text.len div 4

method getMaxContextTokens*(p: AutonomyMockProvider): Future[int] {.async.} =
  return 8192

proc newAutonomyMockProvider(): AutonomyMockProvider =
  AutonomyMockProvider(callCount: 0)

suite "Autonomy Harness Suite - Tasks & Mission Manager & Engine":

  setup:
    let tempMissionsFile = getTempDir() / "test_missions_persistence.json"
    let tempTasksFile = getTempDir() / "test_tasks_persistence.json"

  teardown:
    if fileExists(tempMissionsFile):
      try: removeFile(tempMissionsFile) except: discard
    if fileExists(tempTasksFile):
      try: removeFile(tempTasksFile) except: discard

  test "LongTermTask - step lifecycle, dependencies, and serialization":
    let task = newLongTermTask("Build a library", "In Nim", "agent_1", maxRetries = 2)
    check task.status == Idle
    check task.completionRatio() == 0.0
    
    # 1. Add steps
    task.addStep("Decompose the problem", tags = @["planning"])
    task.addStep("Implement codebase", dependsOn = @[], tags = @["code"])
    
    check task.steps.len == 2
    let step1Id = task.steps[0].id
    let step2Id = task.steps[1].id
    
    # 2. Executable indices
    check task.getNextExecutableStepIndex() == 0
    
    # 3. Add a step with dependency on step1
    task.addStep("Write unit tests", dependsOn = @[step1Id], tags = @["test"])
    let step3Id = task.steps[2].id
    
    # Since step1 is Idle (not Completed), step3 cannot execute yet
    check task.canExecuteStep(2) == false
    
    # 4. Update status and complete step 1
    task.updateStepStatus(step1Id, Active)
    check task.steps[0].status == Active
    
    task.updateStepStatus(step1Id, Completed, output = "Plan done", reflection = "Good step")
    check task.steps[0].status == Completed
    check task.steps[0].output == "Plan done"
    check task.steps[0].reflection == "Good step"
    
    # Step 3 dependency on Step 1 is met, so it should be executable
    check task.canExecuteStep(2) == true
    
    # 5. Skip step 2
    check task.skipStep(step2Id) == true
    check task.steps[1].status == Skipped
    
    # Check completion ratio (1 completed + 1 skipped) / 3 steps = 2/3 = 0.666...
    check abs(task.completionRatio() - 0.666666) < 0.01

    # 6. Retry step 2
    check task.retryStep(step2Id) == true
    check task.steps[1].status == Idle

    # 7. Checkpoints
    task.createCheckpoint("mem_snapshot_abc")
    check task.checkpoints.len == 1
    check task.checkpoints[0].messagesDigest == "mem_snapshot_abc"
    
    # Update step index and rewind via checkpoint
    task.currentStepIndex = 2
    check task.restoreCheckpoint(0) == true
    check task.currentStepIndex == 0
    
    # 8. Serialization roundtrip
    let taskJson = task.toJson()
    let restoredTask = fromJsonTask(taskJson)
    check restoredTask.id == task.id
    check restoredTask.objective == "Build a library"
    check restoredTask.context == "In Nim"
    check restoredTask.ownerAgentId == "agent_1"
    check restoredTask.maxRetries == 2
    check restoredTask.steps.len == 3
    check restoredTask.steps[0].id == step1Id
    check restoredTask.steps[0].status == Completed
    
    # 9. TaskManager persistence
    let mgr = newTaskManager()
    mgr.registerTask(task)
    check mgr.activeTaskId == task.id
    check mgr.getActiveTask().id == task.id
    
    mgr.saveToFile(tempTasksFile)
    check fileExists(tempTasksFile)
    
    let restoredMgr = newTaskManager()
    restoredMgr.loadFromFile(tempTasksFile)
    check restoredMgr.tasks.hasKey(task.id)
    check restoredMgr.tasks[task.id].objective == "Build a library"

  test "MissionManager - templates, scheduling, and dependencies":
    var mc = initMissionControl(tempMissionsFile)
    check mc.templates.hasKey("code")
    check mc.templates.hasKey("research")
    
    # Create mission from templates
    let mid1 = mc.createFromTemplate("code", "Fix compiler errors", "See log", tags = @["hotfix"])
    check mid1.len > 0
    let m1 = mc.getMission(mid1)
    check m1.task.objective == "Fix compiler errors"
    check m1.task.steps.len == 4
    check m1.priority == mpNormal
    check m1.recurrence == mrOnce
    
    # Add dependency
    let mid2 = mc.addMission("Audit fixes", "Analyze math module", priority = mpHigh, recurrence = mrOnce,
                             dependsOn = @[MissionDependency(missionId: mid1, requiredStatus: Completed)])
    let m2 = mc.getMission(mid2)
    check m2.priority == mpHigh
    check mc.canStart(m2) == false # Blocked since m1 is Idle
    
    # Scheduler: pickNextMission should return mid1 because mid2 is blocked
    let picked = mc.pickNextMission()
    check picked.task.id == mid1
    
    # Complete mid1 and check dependencies update
    m1.task.status = Completed
    mc.checkDependencies(mid1)
    
    # Now mid2 dependencies are satisfied
    check mc.canStart(m2) == true
    
    # Scheduler: pickNextMission should pick mid2
    let picked2 = mc.pickNextMission()
    check picked2.task.id == mid2
    
    # Pausing and resuming
    check mc.pauseMission(mid2) == true
    check m2.paused == true
    check m2.task.status == Paused
    check m2.shouldRun() == false # can't start paused
    
    check mc.resumeMission(mid2) == true
    check m2.paused == false
    check m2.task.status == Idle
    
    # Summaries
    let summaryStr = mc.getSummary()
    check "Fix compiler errors" in summaryStr
    check "Audit fixes" in summaryStr
    
    let summaryJson = mc.getJsonSummary()
    check summaryJson.kind == JArray
    check summaryJson.len == 2

    # Save / Load roundtrip
    mc.save()
    check fileExists(tempMissionsFile)
    
    let mcRestored = initMissionControl(tempMissionsFile)
    check mcRestored.missions.hasKey(mid1)
    check mcRestored.missions[mid1].task.objective == "Fix compiler errors"
    check mcRestored.missions[mid2].task.objective == "Audit fixes"
    check mcRestored.missions[mid2].priority == mpHigh
    check mcRestored.missions[mid2].dependsOn.len == 1
    check mcRestored.missions[mid2].dependsOn[0].missionId == mid1

  test "MissionPlanner & CreditTracker - EXP-003 decisions":
    var planner = newMissionPlanner()
    check planner.decomposeStrategy == dsAuto
    
    # Verify defaults
    check planner.decomposePolicy.maxWordsForHeuristic == 5
    check planner.decomposePolicy.allowLLM == true
    
    # Credit Tracker simulation
    var tracker = initCreditTracker()
    
    # Standard strategy score checks
    check tracker.scores[dsHeuristic].avgReward == 0.5
    
    # Record successes and check improvements
    tracker.recordOutcome(dsTemplate, success = true, reward = 1.0)
    tracker.recordOutcome(dsTemplate, success = true, reward = 0.8)
    tracker.recordOutcome(dsHeuristic, success = false, reward = 0.0)
    
    check tracker.scores[dsTemplate].avgReward == 0.9
    check tracker.scores[dsHeuristic].avgReward == 0.0
    
    # Check strategy selection
    let best = tracker.selectBestStrategy("Build custom parser")
    check best == dsTemplate

  test "AutonomyEngine - initialization, hooks, and background job execution":
    let provider = newAutonomyMockProvider()
    let agent = newAgent("AutonomyAgent", provider)
    
    # Custom autonomy config
    var cfg = defaultAutonomyConfig()
    cfg.missionPersistPath = tempMissionsFile
    cfg.stepsPerCycle = 1
    
    let engine = newAutonomyEngine(agent, cfg)
    check engine.mode == amIdle
    check engine.running == false
    engine.installHooks()
    
    # 1. Add mission directly to engine
    let mid = engine.addMission("Run mock tasks", "Mock environment")
    check mid.len > 0
    let m = engine.missionControl.getMission(mid)
    
    # 2. Verify auto-decomposition logic
    m.task.addStep("Execute step 1")
    m.task.status = Active
    
    # 3. Simulate cycle execution
    # Set mode executing
    engine.running = true
    let didWork = waitFor engine.processOneCycle()
    check didWork == true
    check engine.cycleCount == 1
    
    # Clean stop
    engine.stop()
    engine.uninstallHooks()
    check engine.running == false
    
    # 4. Background jobs checks
    let runResult = waitFor engine.agent.tools.callTool("run_background_command", "{\"command\": \"echo 'Autonomy tests'\"}")
    check runResult.status == tsSuccess
    check "Background job started" in runResult.data
    
    # Find jobId in message
    let lines = runResult.data.splitLines()
    var jobId = ""
    for line in lines:
      if "ID:" in line:
        jobId = line.split("ID: ")[1].split(".")[0].strip()
        
    check jobId.len > 0
    check engine.jobs.hasKey(jobId)
    check engine.jobs[jobId].command == "echo 'Autonomy tests'"
    
    # Wait for the command process to complete
    let job = engine.jobs[jobId]
    discard job.process.waitForExit()
    
    # Run a cycle so the engine captures the finished job
    engine.running = true
    let didWorkBackground = waitFor engine.processOneCycle()
    check engine.jobs[jobId].isDone == true
    check engine.jobs[jobId].exitCode == 0
    
    # Read/Check background job status tool
    let checkResult = waitFor engine.agent.tools.callTool("check_background_job", "{\"job_id\": \"" & jobId & "\"}")
    check checkResult.status == tsSuccess
    check "Status: Finished" in checkResult.data
    check "Autonomy tests" in checkResult.data
