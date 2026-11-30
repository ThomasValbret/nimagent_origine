import std/[unittest, options, json, asyncdispatch, strutils]
import ../src/assistant/[assistant_mission, assistant_planner, mission_plan, assistant_mode_executor, swarm_profiles, assistant_runtime_adapter, assistant_async_runner, mission_workspace]
import ../src/providers/base
import ../src/messages

type MockLLM = ref object of LLMProvider
method generate*(p: MockLLM, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock")

suite "Passe 61 - Assistant Planner":
  setup:
    let policy = buildMissionPolicy(amConversation)
    let rp = buildAssistantRuntimePlan(buildAssistantMission("test", "test"), policy)

  test "test_planner_creates_plan_for_planning_mode":
    var m = buildAssistantMission("Je veux faire quelque chose", "run1")
    m.mode = amPlanning
    let plan = buildMissionPlan(m, rp)
    check plan.steps.len > 0
    check plan.steps[0].kind == pskClarify

  test "test_planner_skips_simple_conversation":
    var m = buildAssistantMission("Salut ça va ?", "run2")
    m.mode = amConversation
    let plan = buildMissionPlan(m, rp)
    check plan.steps.len == 0

  test "test_planner_skips_simple_memory_write":
    var m = buildAssistantMission("Rappelle-toi que je m'appelle Alice", "run3")
    m.mode = amPersonalMemory
    let plan = buildMissionPlan(m, rp)
    check plan.steps.len == 0

  test "test_planner_marks_patch_steps_as_dry_run":
    var m = buildAssistantMission("Corrige ce bug complexe s'il te plaît", "run4")
    m.mode = amDebug
    let plan = buildMissionPlan(m, rp)
    check plan.steps.len > 0
    var foundPatch = false
    for s in plan.steps:
      if s.kind == pskPatchProposalDryRun:
        foundPatch = true
        check s.readOnly == false
        check s.forbiddenActions.contains("promotion")
    check foundPatch

  test "test_planner_requires_approval_for_sensitive_actions":
    var m = buildAssistantMission("Corrige ce bug complexe", "run5")
    m.mode = amDebug
    let plan = buildMissionPlan(m, rp)
    var foundApproval = false
    for s in plan.steps:
      if s.requiresApproval:
        foundApproval = true
    check foundApproval

  test "test_planner_never_enables_promotion":
    var m = buildAssistantMission("Corrige ce bug et modifie direct", "run6")
    m.mode = amDebug
    let plan = buildMissionPlan(m, rp)
    for s in plan.steps:
      if s.forbiddenActions.len > 0:
        if s.kind == pskPatchProposalDryRun or s.kind == pskSandboxTest:
          check s.forbiddenActions.contains("promotion")

  test "test_planner_suggests_risk_reviewer_for_risk_review":
    var m = buildAssistantMission("Quels sont les risques de ce projet ?", "run7")
    m.mode = amDocs
    let plan = buildMissionPlan(m, rp)
    var found = false
    for s in plan.steps:
      if s.kind == pskDelegateSubAgent and s.suggestedSwarmProfile == "spRiskReviewer":
        found = true
        check s.readOnly == true
    check found

  test "test_planner_suggests_style_reviewer_for_style_review":
    var m = buildAssistantMission("Revois le style de cet email délicat.", "run8")
    m.mode = amWriting
    let plan = buildMissionPlan(m, rp)
    var found = false
    for s in plan.steps:
      if s.kind == pskDelegateSubAgent and s.suggestedSwarmProfile == "spStyleReviewer":
        found = true
        check s.readOnly == true
    check found

  test "test_planner_suggests_code_architecture_reviewer_for_architecture_review":
    var m = buildAssistantMission("Analyse l'architecture de ce module sans rien modifier.", "run9")
    m.mode = amCode
    let plan = buildMissionPlan(m, rp)
    var found = false
    for s in plan.steps:
      if s.kind == pskDelegateSubAgent and s.suggestedSwarmProfile == "spCodeArchitectureReviewer":
        found = true
        check s.readOnly == true
    check found

  test "test_central_1: Analyse architecture read-only":
    var m = buildAssistantMission("Analyse ce projet, identifie les risques, propose une stratégie d’amélioration, mais ne modifie rien.", "run_central1")
    m.mode = amDocs
    let plan = buildMissionPlan(m, rp)
    check plan.steps.len > 0
    var hasArchOrRisk = false
    for s in plan.steps:
      if s.kind == pskDelegateSubAgent:
        check s.readOnly == true
        if s.suggestedSwarmProfile == "spCodeArchitectureReviewer" or s.suggestedSwarmProfile == "spRiskReviewer":
          hasArchOrRisk = true
          check s.forbiddenActions.contains("patch")
          check s.forbiddenActions.contains("promotion")
    check hasArchOrRisk

  test "test_central_2: Corrige bug":
    var m = buildAssistantMission("Corrige ce bug dans main.nim.", "run_central2")
    m.mode = amDebug
    let plan = buildMissionPlan(m, rp)
    var hasPatch = false
    for s in plan.steps:
      if s.kind == pskPatchProposalDryRun:
        hasPatch = true
    check hasPatch

  test "test_planner_records_plan_in_workspace":
    # Mocker juste pour le run
    var mock = MockLLM()
    let deps = AssistantExecutionDeps(provider: some(mock.LLMProvider))
    var m = buildAssistantMission("Analyse l'architecture du projet", "run_record")
    m.mode = amDocs
    let run = waitFor executeAssistantRunAsync(m, deps)
    let plans = run.workspace.getWorkspaceItemsByKind(wikMissionPlan)
    check plans.len == 1
    check plans[0].content.contains("étapes")
