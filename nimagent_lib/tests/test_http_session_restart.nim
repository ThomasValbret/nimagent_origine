import std/[unittest, json, asyncdispatch, os, strutils, httpclient, options, tables]
import ../src/assistant/[assistant_session_manager, assistant_daemon, assistant_config, assistant_async_runner, assistant_http_server, session_store, conversation_history, assistant_mode_executor]
import ../src/providers/base
import ../src/memory/[personal_memory_store, memory_commit_adapter]

suite "Passe 57 - HTTP Session Restart Recovery":
  let port = 8092
  let baseUrl = "http://127.0.0.1:" & $port
  let testStorePath = ".nimagent/test_sessions_http"
  var srv: AssistantHttpServer
  
  proc serveSafe(s: AssistantHttpServer) {.async.} =
    try:
      await s.serve()
    except OSError:
      discard
      
  setup:
    if dirExists(testStorePath): removeDir(testStorePath)
    createDir(testStorePath)
    let deps = AssistantExecutionDeps(provider: none(LLMProvider))
    let cfg = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, cfg, testStorePath)
    srv = newAssistantHttpServer(sm, port)
    asyncCheck serveSafe(srv)
    
  teardown:
    srv.close()
    if dirExists(testStorePath): removeDir(testStorePath)

  test "test_session_manager_loads_sessions_on_boot":
    # 1. Create a session, save it
    var store = initSessionStore(testStorePath)
    let localDeps = AssistantExecutionDeps(provider: none(LLMProvider))
    let localCfg = getDefaultAssistantConfig()
    let daemon = newAssistantDaemon(localDeps, localCfg)
    let turn = ConversationTurn(userPrompt: "Test restart", mode: "amConversation")
    daemon.history.addTurn(turn)
    store.saveSession(daemon, "sess_reboot")
    
    # 2. Boot a new manager
    let sm2 = newAssistantSessionManager(localDeps, localCfg, testStorePath)
    check sm2.sessions.hasKey("sess_reboot")
    check sm2.sessions["sess_reboot"].history.turns.len == 1
    check sm2.sessions["sess_reboot"].history.turns[0].userPrompt == "Test restart"

  test "test_http_session_list_after_restart":
    # Stop current server
    srv.close()
    
    # Pre-populate session
    var store = initSessionStore(testStorePath)
    let localDeps = AssistantExecutionDeps(provider: none(LLMProvider))
    let localCfg = getDefaultAssistantConfig()
    let daemon = newAssistantDaemon(localDeps, localCfg)
    store.saveSession(daemon, "sess_web1")
    store.saveSession(daemon, "sess_web2")
    
    # Restart server
    let sm2 = newAssistantSessionManager(localDeps, localCfg, testStorePath)
    srv = newAssistantHttpServer(sm2, port)
    asyncCheck serveSafe(srv)
    
    let client = newAsyncHttpClient()
    let resp = waitFor client.request(baseUrl & "/session/list")
    check resp.code == Http200
    let body = parseJson(waitFor resp.body)
    client.close()
    
    let sessions = body["sessions"].getElems()
    var found1 = false
    var found2 = false
    for s in sessions:
      if s.getStr() == "sess_web1": found1 = true
      if s.getStr() == "sess_web2": found2 = true
      
    check found1
    check found2
