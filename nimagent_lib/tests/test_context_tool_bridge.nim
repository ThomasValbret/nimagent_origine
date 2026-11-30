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
  MockProvider = ref object of LLMProvider

method generate*(provider: MockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async, gcsafe.} =
  return Message(role: Assistant, content: "I am a mock agent.")

suite "Context Tool Bridge (Passe 6C)":
  setup:
    let policy = ContextPolicy(allowExec: false, allowGitRead: true)
    let state = initContextualRuntimeState("salut", ".", policy)
    prepareContextualState(state)
    
    let config = ContextToolBridgeConfig(exposeReadOnlyTools: true, exposeGitTools: true, exposeExecTools: true, prefix: "ctx_", maxToolOutputChars: 1000, updateReflectionAfterTool: true)
    let bridge = initContextToolBridge(state, config)
    
    var baseConfig = AgentConfig(systemPrompt: "You are a test agent")
    let provider = MockProvider()
    let agent = newAgent("test_agent", provider, config = baseConfig)

  test "test_bridge_installs_context_tools_without_removing_existing_tools":
    agent.tools.register(Tool(name: "search", description: "Search", schema: %*{}, action: proc(args: JsonNode): Future[ToolResult] {.async.} = return ToolResult(status: tsSuccess, data: "search")))
    let initialToolCount = agent.tools.tools.len
    installContextTools(agent, bridge)
    check agent.tools.tools.len > initialToolCount
    check agent.tools.tools.hasKey("search")
    check agent.tools.tools.hasKey("ctx_read_raw_range")

  test "test_ctx_read_raw_range_adds_view_to_context_window":
    installContextTools(agent, bridge)
    let toolCallStr = """{"path": "nimagent.nimble", "lineStart": "1", "lineEnd": "10"}"""
    let res = waitFor agent.tools.callTool("ctx_read_raw_range", toolCallStr)
    check "View added/updated" in res.data
    check "cvRaw" in res.data
    check state.prepared.get().cw.activeViews().len > 0

  test "test_ctx_read_skeleton_adds_structural_view":
    installContextTools(agent, bridge)
    let toolCallStr = """{"path": "nimagent.nimble"}"""
    let res = waitFor agent.tools.callTool("ctx_read_skeleton", toolCallStr)
    check "View added/updated" in res.data
    check "cvSkeleton" in res.data
    check "lsStructural" in res.data

  test "test_ctx_read_diff_requires_allowGitRead":
    var strictPolicy = ContextPolicy(allowExec: false, allowGitRead: false)
    var strictState = initContextualRuntimeState("salut", ".", strictPolicy)
    prepareContextualState(strictState)
    let strictBridge = initContextToolBridge(strictState, config)
    let strictAgent = newAgent("test_agent", provider, config = baseConfig)
    installContextTools(strictAgent, strictBridge)
    check strictAgent.tools.tools.hasKey("ctx_read_diff") == false
    
  test "test_ctx_run_tests_requires_allowExec":
    var strictPolicy = ContextPolicy(allowExec: false, allowGitRead: true)
    var strictState = initContextualRuntimeState("salut", ".", strictPolicy)
    prepareContextualState(strictState)
    let strictBridge = initContextToolBridge(strictState, config)
    let strictAgent = newAgent("test_agent", provider, config = baseConfig)
    installContextTools(strictAgent, strictBridge)
    check strictAgent.tools.tools.hasKey("ctx_run_tests") == false

  test "test_reflection_marked_dirty_or_updated_after_tool_call":
    let initialReflection = state.lastReflection.get()
    installContextTools(agent, bridge)
    # We ask a task requiring code, to make reflection evaluate missing raw.
    var codeState = initContextualRuntimeState("corrige ce bug", ".", policy)
    prepareContextualState(codeState)
    let codeBridge = initContextToolBridge(codeState, config)
    let codeAgent = newAgent("test_code_agent", provider, config = baseConfig)
    installContextTools(codeAgent, codeBridge)
    
    # Init reflection should say rdNeedRaw
    check codeState.lastReflection.get().decision == rdNeedRaw
    
    let toolCallStr = """{"path": "nimagent.nimble", "lineStart": "1", "lineEnd": "10"}"""
    discard waitFor codeAgent.tools.callTool("ctx_read_raw_range", toolCallStr)
    
    # Now it added a raw view. Reflection should no longer be rdNeedRaw (or at least different)
    let newReflection = codeState.lastReflection.get()
    # It might say rdContinue or something else
    check newReflection.decision != rdNeedRaw
    
  test "test_bridge_does_not_expose_apply_patch":
    installContextTools(agent, bridge)
    check agent.tools.tools.hasKey("ctx_apply_patch") == false
    check agent.tools.tools.hasKey("ctx_run_command") == false
