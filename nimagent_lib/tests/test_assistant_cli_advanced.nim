import std/[unittest, strutils, options, asyncdispatch, os, json]
import ../src/assistant/[assistant_daemon, conversation_history, assistant_cli_commands, assistant_async_runner, assistant_mode_executor, assistant_mission, assistant_config]
import ../src/memory/[personal_memory_store, memory_commit_adapter, memory_candidate]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock response")

suite "Passe 49 - Assistant CLI Advanced":
  let dbPath = "test_cli_advanced_db.json"
  
  setup:
    if fileExists(dbPath): removeFile(dbPath)
    putEnv("NIMAGENT_API_KEY", "super_secret")

  teardown:
    if fileExists(dbPath): removeFile(dbPath)

  test "test_status_command_reports_state":
    let mockLlm = MockLLMProvider()
    var pms = newPersonalMemoryStore(dbPath)
    let deps = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(MemoryCommitBackends(personal: some(pms))))
    var daemon = newAssistantDaemon(deps)
    
    discard waitFor daemon.processTurn("Hello")
    
    let res = daemon.handleCliCommand("/status")
    check res.output.contains("Turn Count : 1")
    check res.output.contains("Provider : ollama")
    check res.output.contains("History Turns : 1")
    check res.output.contains("Promotion Attempted : false")

  test "test_provider_command_changes_provider_without_secret_leak":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    
    let res = daemon.handleCliCommand("/provider lmstudio")
    check daemon.config.providerName == "lmstudio"
    check res.output == "Provider changed to: lmstudio"
    
    let configRes = daemon.handleCliCommand("/config")
    check not configRes.output.contains("super_secret")
    check configRes.output.contains("[REDACTED]")

  test "test_model_command_changes_model":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    
    let res = daemon.handleCliCommand("/model super-model-v2")
    check daemon.config.modelName == "super-model-v2"
    check res.output == "Model changed to: super-model-v2"

  test "test_memory_search_limits_results":
    var pms = newPersonalMemoryStore(dbPath)
    for i in 1..20:
      discard pms.addPersonalMemory(PersonalMemoryRecord(kind: mckPreference, content: "Pref " & $i))
      
    let deps = AssistantExecutionDeps(memoryBackends: some(MemoryCommitBackends(personal: some(pms))))
    var daemon = newAssistantDaemon(deps)
    
    let res = daemon.handleCliCommand("/memory search Pref")
    # maxResults is 10
    check res.output.count("mckPreference") == 10

  test "test_memory_search_does_not_return_secret":
    var pms = newPersonalMemoryStore(dbPath)
    discard pms.addPersonalMemory(PersonalMemoryRecord(kind: mckPreference, content: "Je préfère Alice"))
    # Forced addition of a secret for test (though normal flow prevents it, a DB could be tampered)
    var secretRec = PersonalMemoryRecord(kind: mckSecret, content: "mon mot de passe est 1234")
    secretRec.id = "1"
    pms.records.add(secretRec)
    
    let deps = AssistantExecutionDeps(memoryBackends: some(MemoryCommitBackends(personal: some(pms))))
    var daemon = newAssistantDaemon(deps)
    
    let res = daemon.handleCliCommand("/memory search")
    check res.output.contains("Alice")
    check not res.output.contains("1234")

  test "test_export_audit_writes_safe_file":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    let res = daemon.handleCliCommand("/export-audit")
    check res.output.contains("securely")

  test "test_doctor_detects_missing_provider_key":
    let mockLlm = MockLLMProvider()
    var daemon = newAssistantDaemon(AssistantExecutionDeps(provider: some(mockLlm.LLMProvider)))
    daemon.config.apiKeyEnvVar = "MISSING_KEY_VAR"
    
    let res = daemon.handleCliCommand("/doctor")
    check res.output.contains("[WARN] API Key Env Var")
    check res.output.contains("Promotions disabled by default")
    
    daemon.config.providerName = ""
    let res2 = daemon.handleCliCommand("/doctor")
    check res2.output.contains("[FAIL] Provider not configured")
