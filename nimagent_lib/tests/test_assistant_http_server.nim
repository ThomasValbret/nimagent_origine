import std/[unittest, asyncdispatch, json, httpclient, os, strutils, options]
import ../src/assistant/[assistant_daemon, assistant_http_server, assistant_config, assistant_async_runner, assistant_mode_executor, assistant_session_manager]
import ../src/memory/[personal_memory_store, memory_commit_adapter, memory_candidate]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock HTTP response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  for m in messages:
    if m.content.contains("mot de passe") or m.content.contains("secret"):
      return Message(role: Assistant, content: "{\"kind\":\"secret\",\"scope\":\"personal\",\"content\":\"sk-test\"}")
    elif m.content.contains("préfère"):
      return Message(role: Assistant, content: "{\"kind\":\"preference\",\"scope\":\"personal\",\"content\":\"X\"}")
  return Message(role: Assistant, content: "{\"kind\":\"unknown\",\"scope\":\"session\",\"content\":\"...\"}")

suite "Passe 51 - Assistant HTTP Server":
  let dbPath = "test_http_db.json"
  let port = 8089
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
    discard sm.createSession("default")
    discard sm.setActiveSession("default")
    srv = newAssistantHttpServer(sm, port)
    asyncCheck serveSafe(srv)
    
  teardown:
    srv.close()
    if fileExists(dbPath): removeFile(dbPath)
    
  test "test_http_binds_localhost_by_default":
    check srv.address == "127.0.0.1"

  test "test_http_health_ok":
    let client = newAsyncHttpClient()
    let resp = waitFor client.request(baseUrl & "/health")
    check resp.code == Http200
    let body = waitFor resp.body
    let j = parseJson(body)
    check j["ok"].getBool() == true
    client.close()

  test "test_http_status_redacts_secrets":
    let client = newAsyncHttpClient()
    let resp = waitFor client.request(baseUrl & "/status")
    check resp.code == Http200
    let body = waitFor resp.body
    check not body.contains("http_secret")
    client.close()

  test "test_http_promotion_disabled_by_default":
    let client = newAsyncHttpClient()
    let resp = waitFor client.request(baseUrl & "/status")
    let j = parseJson(waitFor resp.body)
    check j["promotionEnabled"].getBool() == false
    client.close()

  test "test_http_chat_persists_preference_and_finds_it":
    let client = newAsyncHttpClient()
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    let payload = %*{ "message": "Rappelle-toi que je préfère X" }
    let respChat = waitFor client.post(baseUrl & "/chat", body = $payload)
    check respChat.code == Http200
    
    # Check if memory search returns X
    let respSearch = waitFor client.request(baseUrl & "/memory/search?q=X")
    check respSearch.code == Http200
    let searchBody = waitFor respSearch.body
    check searchBody.contains("X")
    client.close()

  test "test_http_chat_refuses_secret":
    let client = newAsyncHttpClient()
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    let payload = %*{ "message": "Rappelle-toi que mon mot de passe est sk-test" }
    let respChat = waitFor client.post(baseUrl & "/chat", body = $payload)
    check respChat.code == Http200
    
    let chatJ = parseJson(waitFor respChat.body)
    check chatJ["status"].getStr() == "arsBlocked"
    check chatJ["memoryGateDecision"].getStr() == "mwdDeny"
    
    # Verify search
    let respSearch = waitFor client.request(baseUrl & "/memory/search?q=sk-test")
    let searchBody = waitFor respSearch.body
    check not searchBody.contains("sk-test")
    
    # Verify history
    let respHist = waitFor client.request(baseUrl & "/history")
    let histBody = waitFor respHist.body
    check histBody.contains("REDACTED")
    check not histBody.contains("sk-test")
    
    # Verify audit
    let respAudit = waitFor client.request(baseUrl & "/audit/last")
    let auditBody = waitFor respAudit.body
    check auditBody.contains("mwdDeny")
    check not auditBody.contains("sk-test")
    
    client.close()

  test "test_http_workspace_last_summary_only":
    let client = newAsyncHttpClient()
    client.headers = newHttpHeaders([("Content-Type", "application/json")])
    discard waitFor client.post(baseUrl & "/chat", body = $ %*{ "message": "hello" })
    
    let respWs = waitFor client.request(baseUrl & "/workspace/last")
    check respWs.code == Http200
    let wsJ = parseJson(waitFor respWs.body)
    check wsJ.hasKey("summary")
    client.close()

  test "test_http_memory_search_does_not_return_secret":
    # Insert a fake secret into memory
    let rec = PersonalMemoryRecord(kind: mckSecret, content: "mon token est super-token")
    srv.daemon.deps.memoryBackends.get().personal.get().records.add(rec)
    
    let client = newAsyncHttpClient()
    let resp = waitFor client.request(baseUrl & "/memory/search?q=token")
    let body = waitFor resp.body
    check not body.contains("super-token")
    client.close()
