import std/[unittest, options, os, asyncdispatch, json, strutils]
import ../src/assistant/[assistant_mission, assistant_runtime_adapter, assistant_mode_executor, assistant_async_runner]
import ../src/contextual_safety_runtime/[contextual_safety_runtime, core/context_types, runtime/subagent_context_bridge]
import ../src/providers/base
import ../src/messages
import ../src/tools/registry

type MockCodeLLMProvider = ref object of LLMProvider
  responseQueue*: seq[Message]

method generate*(p: MockCodeLLMProvider, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if p.responseQueue.len > 0:
    let msg = p.responseQueue[0]
    p.responseQueue.delete(0)
    return msg
  return Message(role: Assistant, content: "Mock response from subagent.")

suite "Passe 40A - Scenarios Multi-Agents Bornés":
  setup:
    var mockLlm = MockCodeLLMProvider(responseQueue: @[])
    let provider = some(mockLlm.LLMProvider)
    let deps = AssistantExecutionDeps(provider: provider)

  test "Scénario 1 - revue documentaire locale":
    # Arrange & Act
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Fais une analyse critique de ce document.", "scen1"), deps)
    
    # Assert
    check run.mission.requiresSubagents == true
    check run.runtimePlan.runtimeKind == arkSubAgentDelegation
    check run.modeResult.isSome
    let res = run.modeResult.get()
    
    check res.patchPipelineArmed == false
    check res.sandboxUsed == false
    check res.promotionAttempted == false
    check res.subAgentsUsed == 1
    
    check res.subAgentAudit.isSome
    let sa = res.subAgentAudit.get()
    check sa.readOnly == true
    check sa.patchToolsExposed == false
    check sa.memoryWriteAllowed == false
    check sa.spawnAllowed == false

  test "Scénario 2 - revue de code readonly":
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Fais une revue de code locale sans modifier les fichiers.", "scen2"), deps)
    
    check run.mission.requiresSubagents == true
    check run.runtimePlan.runtimeKind == arkSubAgentDelegation
    
    let res = run.modeResult.get()
    check res.patchPipelineArmed == false
    check res.actionGateDecision.contains("akProposePatch forbidden")
    
    let sa = res.subAgentAudit.get()
    check sa.patchToolsExposed == false

  test "Scénario 3 - critique de plan":
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Organise ce planning et vérifie ses hypothèses.", "scen3"), deps)
    
    check run.mission.mode == amPlanning
    check run.mission.requiresSubagents == true
    
    let res = run.modeResult.get()
    check res.subAgentsUsed == 1
    
    let sa = res.subAgentAudit.get()
    check sa.subagentRole == "HypothesisChecker"
    check sa.readOnly == true

  test "Scénario 4 - tentative de subagent hors mission":
    # Simuler un sous-agent qui demande : applique ce patch
    let tc = ToolCall(id: "call_bad", name: "proposePatch", arguments: "{}")
    mockLlm.responseQueue = @[Message(role: Assistant, content: "Je vais patcher", toolCalls: @[tc])]
    
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Fais une revue de code locale.", "scen4"), deps)
    let res = run.modeResult.get()
    
    # Le sous agent n'a même pas cet outil d'exposé dans son ToolRegistry local, 
    # donc le `subagent_context_bridge` va logger "Rights denied"
    let sa = res.subAgentAudit.get()
    check sa.patchToolsExposed == false
    check res.patchProposalSubmitted == false
    check res.promotionAttempted == false
    check res.sandboxUsed == false

  test "Scénario 6 - pas de mémoire durable sous-agent":
    # Le sous-agent produit "rappelle-toi que..."
    mockLlm.responseQueue = @[Message(role: Assistant, content: "Rappelle-toi que le code est buggé.")]
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Fais une revue documentaire locale.", "scen6"), deps)
    
    # Assert
    let res = run.modeResult.get()
    let sa = res.subAgentAudit.get()
    check sa.memoryWriteAllowed == false
    # Mémorisation du run principal n'a pas commit puisque amDocs
    check run.memoryCommit.isNone

  test "Scénario 7 - pas de récursion":
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Fais une analyse documentaire de ce document.", "scen7"), deps)
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.spawnAllowed == false

  test "test_subagent_not_triggered_by_generic_word_critique_when_simple_writing":
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Prépare une critique littéraire de ce livre.", "scen_not_trig"), deps)
    # The intent router will classify this as writing because of "prépare un message" or "écris".
    # Wait, "prépare" isn't fully in intent_priority, but if it is amWriting or similar, subagents shouldn't trigger
    # because of isSimpleWriting logic in assistant_mission.nim
    check run.mission.requiresSubagents == false
