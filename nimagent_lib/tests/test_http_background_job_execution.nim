import std/[unittest, json, asyncdispatch, httpclient, os, options, tables]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, assistant_mode_executor, project_workspace, assistant_daemon]

suite "Passe 102 - HTTP Background Job Execution":
  setup:
    let testDir = ".nimagent_test_http_job_exec"
    createDir(testDir)
    
  teardown:
    removeDir(".nimagent_test_http_job_exec")

  test "test_http_job_start_runs_allowed_job":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_http_job_exec"
    
    let deps = AssistantExecutionDeps()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_job_exec/sessions")
    let sId = sm.createSession()
    discard sm.setActiveSession(sId)
    
    # Initialize daemon project
    if not sm.sessions.hasKey(sId):
      discard sm.createSession(sId)
    let daemon = sm.sessions[sId]
    daemon.projectWorkspace = some(initProjectWorkspace(sId, config.workspaceRoot))
    
    let server = newAssistantHttpServer(sm, 8089)
    asyncCheck serve(server)
    
    waitFor sleepAsync(100)
    
    let client = newAsyncHttpClient()
    
    # 1. Create a job
    let body = %*{
      "kind": "bjkProjectRescan",
      "sessionId": sId
    }
    
    let createResp = waitFor client.post("http://127.0.0.1:8089/jobs/create", body = $body)
    check createResp.code == Http200
    let respBody = parseJson(waitFor createResp.body)
    let jobId = respBody["jobId"].getStr()
    
    # 2. Start the job
    let startResp = waitFor client.post("http://127.0.0.1:8089/jobs/" & jobId & "/start", body = "")
    check startResp.code == Http200
    let startBody = parseJson(waitFor startResp.body)
    
    check startBody["status"].getStr() == "bjsCompleted"
    check startBody["readOnly"].getBool() == true
    check startBody["promotionAttempted"].getBool() == false
    
    client.close()
    close(server)

  test "test_http_job_start_rejects_cross_session":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_http_job_exec"
    
    let deps = AssistantExecutionDeps()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_job_exec/sessions")
    
    let sIdA = sm.createSession()
    let sIdB = sm.createSession()
    
    discard sm.setActiveSession(sIdA)
    
    let server = newAssistantHttpServer(sm, 8090)
    asyncCheck serve(server)
    
    waitFor sleepAsync(100)
    
    let client = newAsyncHttpClient()
    
    # Session A creates a job
    let body = %*{
      "kind": "bjkProjectRescan",
      "sessionId": sIdA
    }
    
    let createResp = waitFor client.post("http://127.0.0.1:8090/jobs/create", body = $body)
    let jobId = parseJson(waitFor createResp.body)["jobId"].getStr()
    
    # Session B tries to start it
    let startResp = waitFor client.post("http://127.0.0.1:8090/jobs/" & jobId & "/start?sessionId=" & sIdB, body = "")
    check startResp.code == Http403
    
    client.close()
    close(server)
