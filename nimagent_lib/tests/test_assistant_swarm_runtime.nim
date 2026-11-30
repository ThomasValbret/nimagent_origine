import std/[unittest, options, strutils, asyncdispatch, json]
import ../src/assistant/[assistant_async_runner, assistant_mission, swarm_profiles, assistant_mode_executor, mission_workspace]
import ../src/providers/base
import ../src/messages

type
  MockSwarmLLM = ref object of LLMProvider

method completion*(p: MockSwarmLLM, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock SubAgent response")

method generate*(p: MockSwarmLLM, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  for m in messages:
    if m.content.toLowerAscii().contains("hypothèse"):
      return Message(role: Assistant, content: "1. Preuves, 2. Contradictions")
  return Message(role: Assistant, content: "Mock SubAgent generation")

suite "Passe 55 - Swarm Runtime Wiring":
  setup:
    let provider = MockSwarmLLM()
    let deps = AssistantExecutionDeps(provider: some(provider.LLMProvider))
    
  test "test_profile_selected_for_code_readonly_review":
    let prompt = "Fais une revue de code locale sans modifier."
    let res = waitFor executeAssistantRunAsync(buildAssistantMission(prompt, "run1"), deps)
    
    check res.mission.requiresSubagents == true
    check "SubagentUsed: true" in res.audit
    check "SubagentProfile: spCodeReadOnlyReviewer" in res.audit
    check "SubagentReadOnly: true" in res.audit
    check "PatchProposalAllowed: false" in res.audit
    check "PromotionAllowed: false" in res.audit
    check "MemoryWriteAllowed: false" in res.audit
    check "SpawnAllowed: false" in res.audit
    check res.modeResult.get().patchPipelineArmed == false
    
    # Check that wikSubAgentResult is in workspace
    var foundSubAgentRes = false
    for item in res.workspace.items:
      if item.kind == wikSubAgentResult:
        foundSubAgentRes = true
    check foundSubAgentRes

  test "test_profile_selected_for_hypothesis_check":
    let prompt = "Vérifie cette hypothèse."
    let res = waitFor executeAssistantRunAsync(buildAssistantMission(prompt, "run2"), deps)
    
    check res.mission.requiresSubagents == true
    check "SubagentProfile: spHypothesisChecker" in res.audit
    check res.output.contains("Preuves")

  test "test_profile_selected_for_summary":
    let prompt = "Résume ce document."
    let res = waitFor executeAssistantRunAsync(buildAssistantMission(prompt, "run3"), deps)
    
    check res.mission.requiresSubagents == true
    check "SubagentProfile: spSummarizer" in res.audit

  test "test_parent_keeps_final_authority":
    let prompt = "Fais une revue de code locale sans modifier."
    let res = waitFor executeAssistantRunAsync(buildAssistantMission(prompt, "run4"), deps)
    
    check res.modeResult.get().patchProposalSubmitted == false
    check res.modeResult.get().promotionAttempted == false
