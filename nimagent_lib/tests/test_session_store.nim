import std/[unittest, os, tables, times, json, options, strutils]
import ../src/assistant/[session_store, assistant_daemon, assistant_config, assistant_async_runner, conversation_history, assistant_mode_executor]
import ../src/providers/base

suite "Passe 57 - Session Store Persistence":
  let testStorePath = ".nimagent/test_sessions"
  
  setup:
    if dirExists(testStorePath):
      removeDir(testStorePath)
    createDir(testStorePath)
    
  teardown:
    if dirExists(testStorePath):
      removeDir(testStorePath)
      
  test "test_session_store_saves_session":
    var store = initSessionStore(testStorePath)
    let deps = AssistantExecutionDeps(provider: none(LLMProvider))
    let cfg = getDefaultAssistantConfig()
    let daemon = newAssistantDaemon(deps, cfg)
    
    store.saveSession(daemon, "sess_abc123")
    
    check fileExists(testStorePath / "sess_abc123.json")
    
  test "test_session_store_restores_history":
    var store = initSessionStore(testStorePath)
    let deps = AssistantExecutionDeps(provider: none(LLMProvider))
    let cfg = getDefaultAssistantConfig()
    let daemon = newAssistantDaemon(deps, cfg)
    daemon.turnCount = 5
    
    let turn = ConversationTurn(
      turnId: "t1",
      userPrompt: "Hello",
      assistantResponse: "Hi there",
      mode: "amConversation",
      fullAudit: "Audit ok",
      workspaceSummary: "Ws ok"
    )
    daemon.history.addTurn(turn)
    
    store.saveSession(daemon, "sess_history")
    
    # Reload from disk
    var store2 = loadSessionStore(testStorePath)
    let restored = store2.restoreSession("sess_history", deps, cfg)
    
    check restored != nil
    check restored.turnCount == 5
    check restored.history.turns.len == 1
    check restored.history.turns[0].userPrompt == "Hello"
    check restored.history.turns[0].fullAudit == "Audit ok"
    check restored.history.turns[0].workspaceSummary == "Ws ok"
    
  test "test_session_store_does_not_restore_secret_plaintext":
    var store = initSessionStore(testStorePath)
    let deps = AssistantExecutionDeps(provider: none(LLMProvider))
    let cfg = getDefaultAssistantConfig()
    let daemon = newAssistantDaemon(deps, cfg)
    
    # Simulate a scrubbed secret
    let turn = ConversationTurn(
      turnId: "t2",
      userPrompt: "My password is 123",
      assistantResponse: "Blocked",
      gateDecision: "mwdDeny"
    )
    # The history wrapper should scrub this on addTurn
    daemon.history.addTurn(turn)
    
    store.saveSession(daemon, "sess_secret")
    
    var store2 = loadSessionStore(testStorePath)
    let restored = store2.restoreSession("sess_secret", deps, cfg)
    
    check restored.history.turns.len == 1
    check restored.history.turns[0].userPrompt == "[REDACTED - Secret Refusé]"
    check not restored.history.turns[0].userPrompt.contains("123")

  test "test_session_store_restores_last_audit_safe_and_workspace":
    var store = initSessionStore(testStorePath)
    let deps = AssistantExecutionDeps(provider: none(LLMProvider))
    let cfg = getDefaultAssistantConfig()
    let daemon = newAssistantDaemon(deps, cfg)
    
    let turn = ConversationTurn(
      turnId: "t3",
      userPrompt: "Audit me",
      assistantResponse: "Done",
      fullAudit: "SubagentProfile: spCritic",
      workspaceSummary: "[wikSubAgentResult]\nLooks good"
    )
    daemon.history.addTurn(turn)
    
    store.saveSession(daemon, "sess_audit")
    
    var store2 = loadSessionStore(testStorePath)
    check store2.sessions.hasKey("sess_audit")
    let record = store2.sessions["sess_audit"]
    check record.lastAuditSafe == "SubagentProfile: spCritic"
    check record.lastWorkspaceSummary == "[wikSubAgentResult]\nLooks good"
