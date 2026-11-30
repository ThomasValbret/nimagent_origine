import std/[unittest, strutils, options, asyncdispatch, os, json]
import ../src/assistant/[assistant_daemon, conversation_history, assistant_cli_commands, assistant_config, assistant_tui, assistant_async_runner, assistant_mode_executor]
import ../src/memory/[personal_memory_store, memory_commit_adapter, memory_candidate]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock TUI response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock TUI response")

suite "Passe 50 - Assistant TUI State":
  let dbPath = "test_tui_state_db.json"
  
  setup:
    if fileExists(dbPath): removeFile(dbPath)
    putEnv("NIMAGENT_API_KEY", "tui_secret")

  teardown:
    if fileExists(dbPath): removeFile(dbPath)

  test "test_tui_state_renders_status":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    let tuiState = daemon.renderTuiState()
    
    check tuiState.contains("Status")
    check tuiState.contains("Provider")
    check tuiState.contains("Turn Count : 0")
    check tuiState.contains("Dernier Audit")
    check tuiState.contains("Dernier Workspace")

  test "test_tui_state_redacts_config_secret":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    let tuiState = daemon.renderTuiState()
    
    # renderTuiState does not print config by default, but if we handle a command /config it should be redacted
    let configRes = daemon.handleCliCommand("/config")
    check configRes.output.contains("[REDACTED]")
    check not configRes.output.contains("tui_secret")
    check not tuiState.contains("tui_secret")

  test "test_tui_state_shows_last_workspace_summary":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    discard waitFor daemon.processTurn("Fais un test")
    
    let tuiState = daemon.renderTuiState()
    check tuiState.contains("Workspace")
    check tuiState.contains("Mock TUI response")

  test "test_tui_state_shows_last_audit":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    discard waitFor daemon.processTurn("Autre test")
    
    let tuiState = daemon.renderTuiState()
    check tuiState.contains("Audit")
    check tuiState.contains("Mode : ")

  test "test_tui_does_not_mutate_memory_on_render":
    var pms = newPersonalMemoryStore(dbPath)
    let initLen = pms.records.len
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(MemoryCommitBackends(personal: some(pms)))))
    
    discard daemon.renderTuiState()
    discard daemon.renderTuiState()
    
    check pms.records.len == initLen

  test "test_tui_does_not_enable_promotion":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    let tuiState = daemon.renderTuiState()
    
    # Should be false by default
    check daemon.config.enablePromotion == false
    check tuiState.contains("Promotion Attempted : false")
