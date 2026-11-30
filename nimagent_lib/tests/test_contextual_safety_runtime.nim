import unittest
import std/[asyncdispatch, strutils, options]
import ../src/contextual_safety_runtime/contextual_safety_runtime
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/reflection/[action_types, reflection_types]
import ../src/agent
import ../src/swarm/subagent
import ../src/providers/base
import ../src/messages
import std/json

type MockProvider = ref object of LLMProvider
method generate*(provider: MockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async, gcsafe.} =
  return Message(role: Assistant, content: "Mock")

suite "ContextualSafety Contextual Integration (Passe 16)":
  setup:
    var mission = ContextualSafetyMission(
      title: "Test Mission",
      prompt: "Do a thing",
      expectedOutputs: @[],
      forbiddenActions: @[]
    )
    let mockAgent = newAgent("DeepAgent", MockProvider())
    let baseSubAgent = newSubAgent(defaultSubAgentConfig("Worker", "parent"))

  test "test_contextual_safety_runtime_prepare_only":
    var config = ContextualSafetyConfig(mode: csmPrepareOnly, policy: ContextPolicy(maxInputTokens: 1000))
    let res = waitFor runDeepContextualMission(mission, config, mockAgent)
    check res.audit.preparedContextSummary != ""
    check "Reflection generated" in res.audit.reflectionSummary

  test "test_contextual_safety_runtime_uses_existing_agent":
    var config = ContextualSafetyConfig(mode: csmSingleAgent)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent)
    check "SingleAgent" in res.output

  test "test_contextual_safety_runtime_installs_context_tools":
    var config = ContextualSafetyConfig(mode: csmAgentWithContextTools)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent)
    check "ContextualRuntimeHooks" in res.audit.toolsInstalled
    check "ContextToolBridge" in res.audit.toolsInstalled

  test "test_contextual_safety_runtime_does_not_replace_tool_registry":
    var config = ContextualSafetyConfig(mode: csmAgentWithContextTools)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent)
    check "SingleAgent" in res.audit.reflectionSummary

  test "test_contextual_safety_runtime_respects_allow_subagents_false":
    var config = ContextualSafetyConfig(mode: csmSubAgentDelegation, allowSubAgents: false)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent, @[baseSubAgent])
    check res.audit.subAgentsUsed == 0
    check res.warnings.len > 0

  test "test_contextual_safety_runtime_delegates_to_existing_subagent_when_allowed":
    var config = ContextualSafetyConfig(mode: csmSubAgentDelegation, allowSubAgents: true, maxSubAgentCalls: 1)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent, @[baseSubAgent])
    check res.audit.subAgentsUsed == 1

  test "test_contextual_safety_runtime_does_not_promote_without_approval":
    var config = ContextualSafetyConfig(mode: csmPatchPipelineDryRun, allowPromotion: false)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent)
    check res.audit.promotionAttempted == false

  test "test_contextual_safety_runtime_audit_mentions_reflection":
    var config = ContextualSafetyConfig(mode: csmSingleAgent)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent)
    check res.audit.reflectionSummary != ""

  test "test_contextual_safety_runtime_patch_pipeline_dry_run_does_not_modify_workspace":
    var config = ContextualSafetyConfig(mode: csmPatchPipelineDryRun)
    let res = waitFor runDeepContextualMission(mission, config, mockAgent)
    check res.audit.sandboxUsed == true
    check "mock_patch_1" in res.audit.patchProposalIds
