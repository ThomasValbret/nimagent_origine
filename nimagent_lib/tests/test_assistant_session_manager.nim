import std/[unittest, strutils, os, httpclient, json, asyncdispatch, options]
import ../src/assistant/[assistant_daemon, assistant_http_server, assistant_config, assistant_session_manager, assistant_async_runner, assistant_mode_executor]
import ../src/memory/[personal_memory_store, memory_commit_adapter, memory_candidate]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock HTTP response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  for m in messages:
    if m.content.contains("préfère"):
      return Message(role: Assistant, content: "{\"kind\":\"preference\",\"scope\":\"personal\",\"content\":\"réponses structurées\"}")
  return Message(role: Assistant, content: "{\"kind\":\"unknown\",\"scope\":\"session\",\"content\":\"...\"}")


suite "Passe 53 - Assistant Session Manager":
  let dbPath = "test_sessions_db.json"
  let port = 8091
  let baseUrl = "http://127.0.0.1:" & $port
  var srv: AssistantHttpServer
  
  proc serveSafe(s: AssistantHttpServer) {.async.} =
    try:
      await s.serve()
    except OSError:
      discard
      
  setup:
    if fileExists(dbPath): removeFile(dbPath)
    putEnv("NIMAGENT_API_KEY", "http_secret")
    
    let mockLlm = MockLLMProvider()
    var pms = newPersonalMemoryStore(dbPath)
    let deps = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(MemoryCommitBackends(personal: some(pms))))
    var cfg = getDefaultAssistantConfig()
    cfg.enablePromotion = false
    
    let sm = newAssistantSessionManager(deps, cfg)
    srv = newAssistantHttpServer(sm, port)
    asyncCheck serveSafe(srv)
    
  teardown:
    srv.close()
    if fileExists(dbPath): removeFile(dbPath)

  test "test_create_session":
    let client = newAsyncHttpClient()
    let res = waitFor client.post(baseUrl & "/session/new", body = "")
    check res.code == Http200
    let data = parseJson(waitFor res.body)
    check data.hasKey("sessionId")
    client.close()

  test "test_switch_session":
    let client = newAsyncHttpClient()
    
    let resNew = waitFor client.post(baseUrl & "/session/new", body = "")
    let id1 = parseJson(waitFor resNew.body)["sessionId"].getStr()
    
    let resNew2 = waitFor client.post(baseUrl & "/session/new", body = "")
    let id2 = parseJson(waitFor resNew2.body)["sessionId"].getStr()
    
    # switch to id1
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    let switchRes = waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": id1 })
    check switchRes.code == Http200
    
    # verify status
    let statusRes = waitFor client.request(baseUrl & "/status")
    let status = parseJson(waitFor statusRes.body)
    check status["sessionId"].getStr() == id1
    
    client.close()

  test "test_session_history_isolated":
    let client = newAsyncHttpClient()
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    
    let resNew1 = waitFor client.post(baseUrl & "/session/new", body = "")
    let sessA = parseJson(waitFor resNew1.body)["sessionId"].getStr()
    
    let resNew2 = waitFor client.post(baseUrl & "/session/new", body = "")
    let sessB = parseJson(waitFor resNew2.body)["sessionId"].getStr()
    
    # Session A
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessA })
    discard waitFor client.post(baseUrl & "/chat", body = $ %*{ "message": "hello A" })
    
    # Session B
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessB })
    discard waitFor client.post(baseUrl & "/chat", body = $ %*{ "message": "hello B" })
    
    # Check History B
    let histB = parseJson(waitFor (waitFor client.request(baseUrl & "/history")).body)
    check histB["turns"][0]["userPrompt"].getStr() == "hello B"
    check histB["turns"].len == 1
    
    # Back to Session A
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessA })
    let histA = parseJson(waitFor (waitFor client.request(baseUrl & "/history")).body)
    check histA["turns"][0]["userPrompt"].getStr() == "hello A"
    check histA["turns"].len == 1
    
    client.close()

  test "test_personal_memory_shared_across_sessions":
    let client = newAsyncHttpClient()
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    
    let sessA = parseJson(waitFor (waitFor client.post(baseUrl & "/session/new", body = "")).body)["sessionId"].getStr()
    let sessB = parseJson(waitFor (waitFor client.post(baseUrl & "/session/new", body = "")).body)["sessionId"].getStr()
    
    # Session A writes memory
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessA })
    discard waitFor client.post(baseUrl & "/chat", body = $ %*{ "message": "Rappelle-toi que je préfère les réponses structurées" })
    
    # Session B reads memory
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessB })
    let memRes = waitFor client.request(baseUrl & "/memory/search?q=structurées")
    let memJ = parseJson(waitFor memRes.body)
    
    check memJ["results"].len > 0
    check memJ["results"][0]["content"].getStr().contains("structurées")
    
    client.close()

  test "test_workspace_isolated_per_session":
    let client = newAsyncHttpClient()
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    
    let sessA = parseJson(waitFor (waitFor client.post(baseUrl & "/session/new", body = "")).body)["sessionId"].getStr()
    let sessB = parseJson(waitFor (waitFor client.post(baseUrl & "/session/new", body = "")).body)["sessionId"].getStr()
    
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessA })
    discard waitFor client.post(baseUrl & "/chat", body = $ %*{ "message": "WS A" })
    
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessB })
    let wsB = waitFor client.request(baseUrl & "/workspace/last")
    check wsB.code == Http404
    
    client.close()

  test "test_audit_isolated_per_session":
    let client = newAsyncHttpClient()
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    
    let sessA = parseJson(waitFor (waitFor client.post(baseUrl & "/session/new", body = "")).body)["sessionId"].getStr()
    let sessB = parseJson(waitFor (waitFor client.post(baseUrl & "/session/new", body = "")).body)["sessionId"].getStr()
    
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessA })
    discard waitFor client.post(baseUrl & "/chat", body = $ %*{ "message": "Audit A" })
    
    discard waitFor client.post(baseUrl & "/session/select", body = $ %*{ "sessionId": sessB })
    let auditB = waitFor client.request(baseUrl & "/audit/last")
    check auditB.code == Http404
    
    client.close()
