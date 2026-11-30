import std/[unittest, json]
import ../src/assistant/[mission_plan, mission_plan_render]

suite "Passe 63 - Mission Plan Render":
  test "test_render_mission_plan_summary":
    var p = MissionPlan(id: "p1", steps: @[
      MissionPlanStep(id: "s1", title: "Test", status: pssCompleted, requiresApproval: true)
    ])
    let j = renderSafeMissionPlan(p)
    check j["missionPlanCreated"].getBool() == true
    check j["stepCount"].getInt() == 1
    check j["completedSteps"].getInt() == 1
    check j["requiresApprovalSteps"].getInt() == 1
    
  test "test_render_plan_redacts_sensitive_content":
    var p = MissionPlan(id: "p2", risks: @["Risque 1"])
    let j = renderSafeMissionPlan(p)
    check j["risks"][0].getStr() == "Risque 1"
    check not j.hasKey("prompt")
