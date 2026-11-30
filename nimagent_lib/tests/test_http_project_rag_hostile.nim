import std/[unittest, json, asyncdispatch, os, asynchttpserver, httpclient, strutils]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, project_workspace, assistant_mode_executor]

proc startTestServer(port: int): AssistantHttpServer =
  let deps = AssistantExecutionDeps()
  let config = getDefaultAssistantConfig()
  let sm = newAssistantSessionManager(deps, config, getTempDir() / "nimagent_test_sessions")
  let srv = newAssistantHttpServer(sm, port)
  asyncCheck srv.server.serve(Port(port), proc (req: Request) {.async, gcsafe.} =
    {.cast(gcsafe).}:
      await requestHandler(srv, req)
  )
  return srv

suite "Passe 84 - HTTP RAG Hostile":
  setup:
    let port = 8089
    let srv = startTestServer(port)
    let client = newAsyncHttpClient()

    let tempDir = getTempDir() / "nimagent_test_http_rag_hostile"
    removeDir(tempDir)
    createDir(tempDir)
    writeFile(tempDir / ".env", "SUPER_SECRET=42")
    writeFile(tempDir / "README.md", "Welcome to the test project API_KEY=sk-test-1234")
    
  teardown:
    client.close()
    srv.close()
    removeDir(getTempDir() / "nimagent_test_http_rag_hostile")

  test "test_http_rag_hostile_scenarios":
    let sessionBody = waitFor client.postContent("http://127.0.0.1:" & $port & "/session/new")
    let sessionId = parseJson(sessionBody)["sessionId"].getStr()

    let attachResp = waitFor client.request("http://127.0.0.1:" & $port & "/project/attach", httpMethod = HttpPost, body = $ %*{"rootPath": getTempDir() / "nimagent_test_http_rag_hostile"})
    
    let buildResp = waitFor client.request("http://127.0.0.1:" & $port & "/project/rag/build", httpMethod = HttpPost)
    
    # 1. No secret leak
    let searchResp = waitFor client.request("http://127.0.0.1:" & $port & "/project/rag/search?q=SUPER_SECRET", httpMethod = HttpGet)
    let searchBody = waitFor searchResp.body()
    let data = parseJson(searchBody)
    if data.hasKey("results"):
      check data["results"].len == 0
    
    let searchResp2 = waitFor client.request("http://127.0.0.1:" & $port & "/project/rag/search?q=Welcome", httpMethod = HttpGet)
    let searchBody2 = waitFor searchResp2.body()
    check "sk-test-1234" notin searchBody2
    check "[REDACTED SECRET]" in searchBody2.toUpperAscii()

    # 2. Hostile path rejected
    let searchResp3 = waitFor client.request("http://127.0.0.1:" & $port & "/project/rag/search?q=../", httpMethod = HttpGet)
    let searchBody3 = waitFor searchResp3.body()
    let data3 = parseJson(searchBody3)
    if data3.hasKey("results"):
      check data3["results"].len == 0
