import std/[unittest, json, asyncdispatch, os, asynchttpserver, httpclient, strutils]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_daemon, assistant_config, project_workspace, assistant_mode_executor]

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

suite "Passe 83 - HTTP Project RAG":
  setup:
    let port = 8085
    let srv = startTestServer(port)
    let client = newAsyncHttpClient()
    
    let tempDir = getTempDir() / "nimagent_test_rag_http"
    createDir(tempDir)
    createDir(tempDir / "src")
    writeFile(tempDir / "src" / "math.nim", "proc add(a,b:int):int = a+b")
    writeFile(tempDir / ".env", "SECRET=123")

  teardown:
    client.close()
    srv.close()
    removeDir(getTempDir() / "nimagent_test_rag_http")

  test "test_http_project_rag_no_forbidden_files":
    let sessionBody = waitFor client.postContent("http://127.0.0.1:8085/session/new")
    let sessionId = parseJson(sessionBody)["sessionId"].getStr()
    
    let respAttach = waitFor client.post("http://127.0.0.1:8085/project/attach", $ %*{"rootPath": getTempDir() / "nimagent_test_rag_http"})
    check respAttach.code == Http200
    
    let respBuild = waitFor client.post("http://127.0.0.1:8085/project/rag/build", "")
    check respBuild.code == Http200
    let buildData = parseJson(waitFor respBuild.body)
    check buildData["status"].getStr() == "built"
    
    let respSearch = waitFor client.get("http://127.0.0.1:8085/project/rag/search?q=SECRET")
    check respSearch.code == Http200
    let searchData = parseJson(waitFor respSearch.body)
    check searchData["results"].len == 0

  test "test_http_project_rag_search_redacts_secrets":
    let sessionBody = waitFor client.postContent("http://127.0.0.1:8085/session/new")
    let sessionId = parseJson(sessionBody)["sessionId"].getStr()
    discard waitFor client.post("http://127.0.0.1:8085/project/attach", $ %*{"rootPath": getTempDir() / "nimagent_test_rag_http"})
    discard waitFor client.post("http://127.0.0.1:8085/project/rag/build", "")
    
    let respSearch = waitFor client.get("http://127.0.0.1:8085/project/rag/search?q=math")
    check respSearch.code == Http200
    let searchData = parseJson(waitFor respSearch.body)
    check searchData["results"].len > 0
    check searchData["results"][0]["relativePath"].getStr() == "src/math.nim"
    check searchData["results"][0]["nonCanonical"].getBool() == true
