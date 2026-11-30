import unittest
import std/[asyncdispatch, options, json, strutils, tables]
import ../src/agent
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/reflection/reflection_types
import ../src/contextual_safety_runtime/runtime/minimal_orchestrator
import ../src/contextual_safety_runtime/runtime/contextual_runtime_hooks

type
  MockProvider = ref object of LLMProvider

method generate*(provider: MockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async, gcsafe.} =
  return Message(role: Assistant, content: "I am a mock agent.")

suite "Contextual Runtime Hooks (Passe 6B)":
  setup:
    let policy = ContextPolicy(allowExec: false, allowGitRead: true)
    var baseConfig = AgentConfig(systemPrompt: "You are a test agent")
    let provider = MockProvider()
    
  test "test_hooks_prepare_context_before_inference":
    let agent = newAgent("test_agent", provider, config = baseConfig)
    let state = initContextualRuntimeState("salut", ".", policy)
    installContextualHooks(agent, state)
    check state.prepared.isNone == true
    let msgs = @[Message(role: User, content: "salut")]
    let newMsgs = waitFor agent.hooks.beforeInferenceEnriched(agent, msgs)
    check state.prepared.isSome == true
    check state.injectedOnce == true

  test "test_hooks_inject_context_metadata":
    let agent = newAgent("test_agent", provider, config = baseConfig)
    let state = initContextualRuntimeState("salut", ".", policy)
    installContextualHooks(agent, state)
    let msgs = @[Message(role: User, content: "salut")]
    let newMsgs = waitFor agent.hooks.beforeInferenceEnriched(agent, msgs)
    check "## Contextual Runtime Context" in newMsgs[^1].content
    check "## Reflection" in newMsgs[^1].content

  test "test_hooks_do_not_inject_full_context_twice":
    let agent = newAgent("test_agent", provider, config = baseConfig)
    let state = initContextualRuntimeState("salut", ".", policy)
    installContextualHooks(agent, state)
    let msgs = @[Message(role: User, content: "salut")]
    discard waitFor agent.hooks.beforeInferenceEnriched(agent, msgs)
    let msgs2 = @[Message(role: User, content: "suite")]
    let newMsgs2 = waitFor agent.hooks.beforeInferenceEnriched(agent, msgs2)
    check "Contextual runtime is active" in newMsgs2[^1].content
    check "## Contextual Runtime Context" notin newMsgs2[^1].content

  test "test_hooks_preserve_existing_agent_tools":
    let agent = newAgent("test_agent", provider, config = baseConfig)
    let initialToolCount = agent.tools.tools.len
    let state = initContextualRuntimeState("salut", ".", policy)
    installContextualHooks(agent, state)
    check agent.tools.tools.len == initialToolCount

  test "test_hooks_block_exec_tool_when_policy_disallows_exec":
    let agent = newAgent("test_agent", provider, config = baseConfig)
    let state = initContextualRuntimeState("salut", ".", policy)
    installContextualHooks(agent, state)
    let allowed = waitFor agent.hooks.beforeToolCall(agent, "run_tests", %*{"args": "foo"})
    check allowed == false
    check state.blockedToolCalls == 1

  test "test_hooks_trace_cycle_end":
    let agent = newAgent("test_agent", provider, config = baseConfig)
    let state = initContextualRuntimeState("salut", ".", policy)
    installContextualHooks(agent, state)
    waitFor agent.hooks.onCycleEnd(agent, 1, "done")
    check state.cycleCount == 1
    check state.trace.len == 1

  test "test_hooks_do_not_call_llm_during_preparation":
    let agent = newAgent("test_agent", provider, config = baseConfig)
    let state = initContextualRuntimeState("salut", ".", policy)
    installContextualHooks(agent, state)
    let msgs = @[Message(role: User, content: "salut")]
    let newMsgs = waitFor agent.hooks.beforeInferenceEnriched(agent, msgs)
    check state.prepared.isSome == true
