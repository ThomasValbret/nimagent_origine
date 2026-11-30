import std/unittest
import ../src/assistant/mission_plan
import ../src/assistant/assistant_mission

suite "Passe 61 - Mission Plan Structs":
  test "test_mission_plan_step_creation":
    let step = MissionPlanStep(
      id: "step_1",
      kind: pskClarify,
      title: "Clarify user intent",
      rationale: "Need more info",
      requiredMode: amConversation,
      requiresApproval: false,
      readOnly: true,
      status: pssPlanned
    )
    check step.id == "step_1"
    check step.kind == pskClarify
    check step.readOnly == true
    check step.status == pssPlanned
    
  test "test_mission_plan_creation":
    let plan = MissionPlan(
      id: "plan_123",
      missionId: "miss_001",
      userGoal: "Fix the bug",
      steps: @[],
      risks: @["High complexity"],
      missingInfo: @["Error log"],
      stopConditions: @["Tests pass"]
    )
    check plan.id == "plan_123"
    check plan.missionId == "miss_001"
    check plan.risks.len == 1
    check plan.stopConditions[0] == "Tests pass"
