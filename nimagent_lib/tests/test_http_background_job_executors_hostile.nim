import std/[unittest, json, asyncdispatch, httpclient, os, options, tables]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, assistant_mode_executor, background_jobs, background_job_store, project_workspace, assistant_daemon]

suite "Passe 103 - HTTP Background Job Executors Hostile":
  setup:
    let testDir = getCurrentDir() / ".nimagent_test_http_executors_hostile"
    createDir(testDir)
    
  teardown:
    removeDir(getCurrentDir() / ".nimagent_test_http_executors_hostile")

  test "test_executor_cross_session_start_denied":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = getCurrentDir() / ".nimagent_test_http_executors_hostile"
    
    let deps = AssistantExecutionDeps()
    let sm = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_http_executors_hostile/sessions")
    
    let sIdA = sm.createSession()
    let sIdB = sm.createSession()
    
    discard sm.setActiveSession(sIdA)
    
    let server = newAssistantHttpServer(sm, 8092)
    try:
      asyncCheck serve(server)
      
      waitFor sleepAsync(100)
      
      let client = newAsyncHttpClient()
      
      # Session A creates a job
      let body = %*{
        "kind": "bjkProjectRescan",
        "sessionId": sIdA
      }
      
      let createResp = waitFor client.post("http://127.0.0.1:8092/jobs/create", body = $body)
      let jobId = parseJson(waitFor createResp.body)["jobId"].getStr()
      
      # Session B tries to start it
      let startResp = waitFor client.post("http://127.0.0.1:8092/jobs/" & jobId & "/start?sessionId=" & sIdB, body = "")
      check startResp.code == Http403
      
      client.close()
    finally:
      close(server)
