import unittest
import std/[asyncdispatch, options, json, strutils, tables]
import ../src/agent
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/reflection/reflection_types
import ../src/contextual_safety_runtime/runtime/minimal_orchestrator
import ../src/contextual_safety_runtime/runtime/contextual_agent_runner

type
  MockProvider = ref object of LLMProvider

method generate*(provider: MockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async, gcsafe.} =
  return Message(role: Assistant, content: "I am a mock agent.")

suite "Contextual Agent Runner (Passe 6A)":
  setup:
    let policy = ContextPolicy(allowExec: false, allowGitRead: true)
    let config = ContextualAgentConfig(mode: crmSingleAgentRun, maxAgentSteps: 5, stopOnCriticalReflection: true)
    
    var baseConfig = AgentConfig(systemPrompt: "You are a test agent")
    let provider = MockProvider()
    let agent = newAgent("test_agent", provider, config = baseConfig)

  test "test_build_contextual_prompt_contains_context_metadata":
    let p = prepareContextForTask("salut", ".", policy)
    let enriched = buildContextualPrompt("salut", p)
    check "## Contextual Runtime Context" in enriched
    check "## Instructions" in enriched

  test "test_build_contextual_prompt_contains_reflection":
    let p = prepareContextForTask("salut", ".", policy)
    let enriched = buildContextualPrompt("salut", p)
    check "## Runtime Reflection" in enriched
    check "Decision: rdNeedMoreContext" in enriched

  test "test_run_contextual_agent_stops_before_llm_on_critical_reflection":
    let res = waitFor runContextualAgent(agent, "corrige ce bug", "path/that/does/not/exist", policy, config)
    check res.stoppedByReflection == true
    check res.agentOutput == ""

  test "test_run_contextual_agent_calls_existing_agent_run_when_allowed":
    let res = waitFor runContextualAgent(agent, "salut", ".", policy, config)
    check res.stoppedByReflection == false
    check res.agentOutput == "I am a mock agent."

  test "test_contextual_runner_does_not_modify_agent_tools":
    let initialToolCount = agent.tools.tools.len
    let res = waitFor runContextualAgent(agent, "salut", ".", policy, config)
    check agent.tools.tools.len == initialToolCount
