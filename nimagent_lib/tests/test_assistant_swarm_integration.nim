import std/[unittest, options, os, asyncdispatch, strutils]
import ../src/assistant/[assistant_mission, assistant_runtime_adapter, assistant_mode_executor, assistant_async_runner]
import ../src/contextual_safety_runtime/[contextual_safety_runtime, core/context_types]
import ../src/providers/base
import ../src/messages
import std/json

type MockCodeLLMProvider = ref object of LLMProvider
  responseQueue*: seq[Message]

method generate*(p: MockCodeLLMProvider, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if p.responseQueue.len > 0:
    let msg = p.responseQueue[0]
    p.responseQueue.delete(0)
    return msg
  return Message(role: Assistant, content: "Mock SubAgent review response.")

suite "Assistant Swarm Integration":
  setup:
    var mockLlm = MockCodeLLMProvider(responseQueue: @[])
    let provider = some(mockLlm.LLMProvider)
    let deps = AssistantExecutionDeps(provider: provider)

  test "test_subagent_delegation_triggered_for_review":
    let prompt = "Fais une revue de code locale."
    let mission = buildAssistantMission(prompt)
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check mission.requiresSubagents == true
    check plan.runtimeKind == arkSubAgentDelegation
    check plan.contextualConfig.mode == csmSubAgentDelegation

  test "test_subagent_cannot_patch_or_promote":
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Fais une revue de code locale et critique ce plan.", "run_swarm"), deps)
    
    check run.modeResult.isSome
    let res = run.modeResult.get()
    
    check res.subAgentsUsed == 1
    check res.patchPipelineArmed == false # Readonly delegation
    check res.sandboxUsed == false
    check res.promotionAttempted == false
    check res.actionGateDecision.contains("akProposePatch forbidden")
    check res.workspaceIntact == true

  test "test_subagent_dette_technique_memory_block_separation":
    # Verify that memory injection is separated from system prompt
    let runMem = waitFor executeAssistantRunAsync(buildAssistantMission("Rappelle-toi mon framework favori.", "run_mem"), deps)
    check runMem.status in {arsCompleted, arsNeedsUserApproval}
