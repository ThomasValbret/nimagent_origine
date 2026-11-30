import std/[unittest, strutils]
import ../src/assistant/[mission_plan, mission_plan_runtime, assistant_mission]

suite "Passe 62 - Mission Plan Runtime":
  setup:
    var plan = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", kind: pskMemorySearch, status: pssPlanned),
      MissionPlanStep(id: "s2", kind: pskDelegateSubAgent, status: pssPlanned),
      MissionPlanStep(id: "s3", kind: pskPatchProposalDryRun, status: pssPlanned),
      MissionPlanStep(id: "s4", kind: pskAskUserApproval, requiresApproval: true, status: pssPlanned)
    ])

  test "test_plan_runtime_records_memory_retrieval":
    updatePlanWithEvent(plan, PlanRuntimeEvent(kind: prekMemoryRetrieved))
    check plan.steps[0].status == pssCompleted
    check plan.steps[1].status == pssPlanned

  test "test_plan_runtime_records_subagent_use":
    updatePlanWithEvent(plan, PlanRuntimeEvent(kind: prekSubAgentUsed))
    check plan.steps[1].status == pssCompleted

  test "test_plan_runtime_records_patch_dry_run":
    updatePlanWithEvent(plan, PlanRuntimeEvent(kind: prekPatchProposalPrepared))
    check plan.steps[2].status == pssCompleted

  test "test_plan_runtime_blocks_promotion_without_approval":
    let chk = checkActionAgainstPlan(plan, "promotion")
    check chk.ok == false
    check chk.blocked == true
    check chk.reason.contains("approbation humaine")

  test "test_action_blocked_event_marks_step_blocked":
    updatePlanWithEvent(plan, PlanRuntimeEvent(kind: prekActionBlocked, relatedStepId: "s3", summary: "Refusé"))
    check plan.steps[2].status == pssBlocked
    check plan.warnings.len > 0
