import std/[unittest, json, asyncdispatch, httpclient, os]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, assistant_mode_executor, background_jobs, background_job_store]

suite "Passe 104 - HTTP Background Job Persistence":
  setup:
    let testDir = getCurrentDir() / ".nimagent_test_http_persistence"
    createDir(testDir)
    createDir(testDir / "sessions")
    
  teardown:
    removeDir(getCurrentDir() / ".nimagent_test_http_persistence")

  test "test_http_jobs_survive_session_restart":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = getCurrentDir() / ".nimagent_test_http_persistence"
    let deps = AssistantExecutionDeps()
    
    var sm1 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_http_persistence/sessions")
    let sId = sm1.createSession("http-resume-session")
    discard sm1.setActiveSession(sId)
    
    let server1 = newAssistantHttpServer(sm1, 8093)
    var client = newAsyncHttpClient()
    
    try:
      asyncCheck serve(server1)
      waitFor sleepAsync(100)
      
      let body = %*{
        "kind": "bjkProjectRescan",
        "sessionId": sId
      }
      let createResp = waitFor client.post("http://127.0.0.1:8093/jobs/create", body = $body)
      let jobId = parseJson(waitFor createResp.body)["jobId"].getStr()
      
      sm1.saveSession(sId)
    finally:
      close(server1)
      
    # Restart
    var sm2 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_http_persistence/sessions")
    discard sm2.setActiveSession(sId)
    
    let server2 = newAssistantHttpServer(sm2, 8094)
    var client2 = newAsyncHttpClient()
    try:
      asyncCheck serve(server2)
      waitFor sleepAsync(100)
      
      let listResp = waitFor client2.get("http://127.0.0.1:8094/jobs/list?sessionId=" & sId)
      let listJson = parseJson(waitFor listResp.body)
      
      let jobsArray = listJson["jobs"]
      check jobsArray.kind == JArray
      check jobsArray.len > 0
      
      var found = false
      for j in jobsArray:
        if j["id"].getStr() != "":
          found = true
          check j["status"].getStr() == "bjsQueued"
          
      check found == true
    finally:
      close(server2)
      client2.close()
      client.close()

  test "test_http_interrupted_job_requires_explicit_start":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = getCurrentDir() / ".nimagent_test_http_persistence"
    let deps = AssistantExecutionDeps()
    
    var sm1 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_http_persistence/sessions")
    let sId = sm1.createSession("http-interrupted-session")
    discard sm1.setActiveSession(sId)
    
    let job = sm1.jobStore.enqueueJob(bjkProjectRescan, sId, 100)
    var runningJob = sm1.jobStore.getJob(job.id)
    runningJob.status = bjsRunning
    sm1.jobStore.updateJob(runningJob)
    
    sm1.saveSession(sId)
    
    var sm2 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_http_persistence/sessions")
    discard sm2.setActiveSession(sId)
    
    let server = newAssistantHttpServer(sm2, 8095)
    var client = newAsyncHttpClient()
    try:
      asyncCheck serve(server)
      waitFor sleepAsync(100)
      
      let listResp = waitFor client.get("http://127.0.0.1:8095/jobs/list?sessionId=" & sId)
      let listJson = parseJson(waitFor listResp.body)
      
      let jobsArray = listJson["jobs"]
      var found = false
      for j in jobsArray:
        if j["id"].getStr() == job.id:
          found = true
          check j["status"].getStr() == "bjsInterrupted"
          
      check found == true
    finally:
      close(server)
      client.close()
