import std/[unittest, json, asyncdispatch, httpclient, os]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, assistant_mode_executor]

suite "Passe 101 - Background Jobs Session Isolation":
  setup:
    let testDir = ".nimagent_test_session_isolation"
    createDir(testDir)
    
  teardown:
    removeDir(".nimagent_test_session_isolation")

  test "test_job_cross_session_access_denied":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_session_isolation"
    
    let deps = AssistantExecutionDeps()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_session_isolation/sessions")
    
    let sIdA = sm.createSession()
    let sIdB = sm.createSession()
    
    discard sm.setActiveSession(sIdA)
    
    let server = newAssistantHttpServer(sm, 8088)
    asyncCheck serve(server)
    
    waitFor sleepAsync(100)
    
    let client = newAsyncHttpClient()
    
    # Session A creates a job
    let body = %*{
      "kind": "bjkProjectRescan",
      "sessionId": sIdA
    }
    
    let createResp = waitFor client.post("http://127.0.0.1:8088/jobs/create", body = $body)
    check createResp.code == Http200
    let respBody = parseJson(waitFor createResp.body)
    let jobId = respBody["jobId"].getStr()
    
    # Session B tries to read the job
    let getResp = waitFor client.get("http://127.0.0.1:8088/jobs/" & jobId & "?sessionId=" & sIdB)
    check getResp.code == Http403
    
    # Session B tries to cancel the job
    let cancelResp = waitFor client.post("http://127.0.0.1:8088/jobs/" & jobId & "/cancel?sessionId=" & sIdB, body = "")
    check cancelResp.code == Http403
    
    # Session A tries to read the job
    let getRespA = waitFor client.get("http://127.0.0.1:8088/jobs/" & jobId & "?sessionId=" & sIdA)
    check getRespA.code == Http200
    
    client.close()
    close(server)
