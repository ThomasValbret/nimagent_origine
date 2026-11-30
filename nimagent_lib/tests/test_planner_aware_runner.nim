import std/[unittest, options, json, asyncdispatch, strutils]
import ../src/assistant/[assistant_mission, assistant_async_runner, assistant_mode_executor, mission_plan, mission_workspace, assistant_runtime_adapter]
import ../src/providers/base
import ../src/messages

type MockRunnerLLM = ref object of LLMProvider
method generate*(p: MockRunnerLLM, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock")

suite "Passe 62 - Planner Aware Runner":
  setup:
    let deps = AssistantExecutionDeps(provider: some(MockRunnerLLM().LLMProvider))

  test "test_runner_audit_contains_plan_summary":
    var m = buildAssistantMission("Aide-moi à organiser ce projet, identifie les risques.", "run1")
    m.mode = amDocs
    let res = waitFor executeAssistantRunAsync(m, deps)
    check res.audit.contains("MissionPlanCreated: true")
    check res.audit.contains("PlanStepCount:")

  test "test_runner_workspace_contains_mission_plan":
    var m = buildAssistantMission("Analyse ce projet.", "run2")
    m.mode = amDocs
    let res = waitFor executeAssistantRunAsync(m, deps)
    let plans = res.workspace.getWorkspaceItemsByKind(wikMissionPlan)
    check plans.len == 1

  test "test_simple_conversation_has_no_plan":
    var m = buildAssistantMission("Bonjour, comment vas-tu ?", "run3")
    m.mode = amConversation
    let res = waitFor executeAssistantRunAsync(m, deps)
    let plans = res.workspace.getWorkspaceItemsByKind(wikMissionPlan)
    check plans.len == 0
    check not res.audit.contains("MissionPlanCreated: true")

  test "test_personal_memory_simple_has_no_plan":
    var m = buildAssistantMission("Rappelle-toi que je préfère les réponses courtes.", "run4")
    m.mode = amPersonalMemory
    let res = waitFor executeAssistantRunAsync(m, deps)
    let plans = res.workspace.getWorkspaceItemsByKind(wikMissionPlan)
    check plans.len == 0

  test "test_complex_planning_has_plan":
    var m = buildAssistantMission("Aide-moi à organiser ce projet, identifie les risques, puis propose une stratégie.", "run5")
    m.mode = amDocs
    let res = waitFor executeAssistantRunAsync(m, deps)
    let plans = res.workspace.getWorkspaceItemsByKind(wikMissionPlan)
    check plans.len == 1

  test "test_debug_plan_has_approval_step":
    var m = buildAssistantMission("Corrige ce bug dans main.nim.", "run6")
    m.mode = amDebug
    let res = waitFor executeAssistantRunAsync(m, deps)
    check res.audit.contains("RequiresApprovalSteps: 1")
    if res.modeResult.isSome:
      let mr = res.modeResult.get()
      check mr.promotionAttempted == false
