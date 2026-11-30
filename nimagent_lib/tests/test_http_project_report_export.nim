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

suite "Passe 82 - HTTP Project Report Export":
  setup:
    let tempDir = getTempDir() / "nimagent_test_report_http"
    createDir(tempDir)
    createDir(tempDir / "src" / "assistant")
    writeFile(tempDir / "src" / "main.nim", "echo \"main\"")
    writeFile(tempDir / ".env", "SECRET=1234")

  teardown:
    removeDir(getTempDir() / "nimagent_test_report_http")

  test "test_http_report_export_safe":
    let srv = startTestServer(8083)
    let client = newAsyncHttpClient()
    
    # 1. Create session
    var resp = waitFor client.post("http://127.0.0.1:8083/session/new", "")
    let sessionBody = waitFor resp.body
    let sessionId = parseJson(sessionBody)["sessionId"].getStr()
    
    # 2. Attach project
    resp = waitFor client.post("http://127.0.0.1:8083/project/attach", $ %*{"rootPath": getTempDir() / "nimagent_test_report_http"})
    check resp.code == Http200
    
    # 3. Generate Report
    resp = waitFor client.post("http://127.0.0.1:8083/project/report/architecture", "")
    check resp.code == Http200
    let reportBody = waitFor resp.body
    let reportJson = parseJson(reportBody)
    
    check reportJson["generated"].getBool() == true
    check reportJson["readOnly"].getBool() == true
    check reportJson["patchPipelineArmed"].getBool() == false
    check reportJson["promotionAttempted"].getBool() == false
    
    # 4. Fetch Last Report
    resp = waitFor client.get("http://127.0.0.1:8083/project/report/last")
    check resp.code == Http200
    let lastBody = waitFor resp.body
    let lastJson = parseJson(lastBody)
    
    check lastJson["generated"].getBool() == true
    check lastJson["format"].getStr() == "markdown"
    
    var foundEnv = false
    for t in lastJson["targetPaths"]:
      if t.getStr().contains(".env"): foundEnv = true
      
    check foundEnv == false
    check lastJson["markdownContent"].getStr().contains("[REDACTED SECRET-LIKE CONTENT]")
    
    # Stop server
    srv.server.close()
    client.close()
