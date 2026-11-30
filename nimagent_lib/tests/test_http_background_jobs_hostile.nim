import std/[unittest, json, asyncdispatch, httpclient, os]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, assistant_mode_executor]

suite "Passe 101 - HTTP Background Jobs Hostile":
  setup:
    let testDir = ".nimagent_test_http_jobs_hostile"
    createDir(testDir)
    
  teardown:
    removeDir(".nimagent_test_http_jobs_hostile")

  test "test_http_jobs_reject_promote_kind":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_http_jobs_hostile"
    
    let deps = AssistantExecutionDeps()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_jobs_hostile/sessions")
    let sId = sm.createSession()
    discard sm.setActiveSession(sId)
    
    let server = newAssistantHttpServer(sm, 8087)
    asyncCheck serve(server)
    
    waitFor sleepAsync(100)
    
    let client = newAsyncHttpClient()
    
    let body = %*{
      "kind": "bjkPromotePatch",
      "sessionId": sId
    }
    
    let resp = waitFor client.post("http://127.0.0.1:8087/jobs/create", body = $body)
    check resp.code == Http400
    
    client.close()
    close(server)
