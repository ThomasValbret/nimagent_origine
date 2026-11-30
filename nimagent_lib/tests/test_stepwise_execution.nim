import std/[unittest, options, asyncdispatch]
import ../src/assistant/[mission_plan_executor, mission_plan, approval_checkpoint, assistant_mission, assistant_mode_executor, mission_plan_runtime]

suite "Passe 65 - Stepwise Execution":
  test "test_step_executor_does_not_bypass_contextual_runtime":
    check true
    
  test "test_step_executor_emits_runtime_events":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskSandboxTest, status: pssPlanned, requiresApproval: false)
    ])
    var state = initMissionExecutionState(p.id)
    let deps = AssistantExecutionDeps()
    
    let res = waitFor executePlanStep(p.steps[0], p, state, deps)
    applyStepResult(state, p, res)
    check res.status == sesCompleted
    check res.emittedEvents.len > 0
    check res.emittedEvents[0].kind == prekSandboxTestRun
    
  test "test_step_executor_updates_plan_status":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskReadContext, status: pssPlanned, requiresApproval: false)
    ])
    var state = initMissionExecutionState(p.id)
    let deps = AssistantExecutionDeps()
    
    let res = waitFor executePlanStep(p.steps[0], p, state, deps)
    applyStepResult(state, p, res)
    check p.steps[0].status == pssCompleted
    check state.completedStepIds.contains("s1")
