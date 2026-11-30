import unittest
import std/[asyncdispatch, options, json, strutils, tables]
import ../src/agent
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/context/context_window
import ../src/contextual_safety_runtime/reflection/reflection_types
import ../src/contextual_safety_runtime/runtime/minimal_orchestrator
import ../src/contextual_safety_runtime/runtime/contextual_runtime_hooks
import ../src/contextual_safety_runtime/runtime/context_tool_bridge

type
  MockToolCallingProvider = ref object of LLMProvider
    cycleCount*: int

method generate*(provider: MockToolCallingProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async, gcsafe.} =
  provider.cycleCount += 1
  if provider.cycleCount == 1:
    let toolCall = ToolCall(id: "call_123", name: "ctx_read_raw_range", arguments: """{"path": "src/contextual_safety_runtime/context/context_window.nim", "lineStart": "1", "lineEnd": "80"}""")
    return Message(role: Assistant, content: "", toolCalls: @[toolCall])
  else:
    return Message(role: Assistant, content: "J'ai maintenant lu le brut ciblé.")

suite "Contextual Agent Tool Flow (Passe 7A)":
  setup:
    let policy = ContextPolicy(allowExec: false, allowGitRead: true)
    let state = initContextualRuntimeState("corrige ce bug dans context_window", ".", policy)
    prepareContextualState(state)
    
    let configBridge = ContextToolBridgeConfig(exposeReadOnlyTools: true, exposeGitTools: true, exposeExecTools: true, prefix: "ctx_", maxToolOutputChars: 1000, updateReflectionAfterTool: true)
    let bridge = initContextToolBridge(state, configBridge)
    
    var baseConfig = AgentConfig(systemPrompt: "You are a test agent", maxSteps: 3)
    let provider = MockToolCallingProvider(cycleCount: 0)
    let agent = newAgent("test_agent", provider, config = baseConfig)

  test "test_agent_requests_and_receives_context_dynamically":
    installContextualHooks(agent, state)
    installContextTools(agent, bridge)
    
    discard waitFor agent.run("corrige ce bug dans context_window")
    
    check state.prepared.isSome == true
    check provider.cycleCount == 2
    
    let views = state.prepared.get().cw.activeViews()
    var hasRaw = false
    for v in views:
      if v.kind == cvRaw and v.sourceUri.isSome and v.sourceUri.get() == "src/contextual_safety_runtime/context/context_window.nim":
        hasRaw = true
        break
    check hasRaw == true
    
    let finalReflection = state.lastReflection.get()
    check finalReflection.decision != rdNeedRaw
    
    check state.injectedOnce == true
