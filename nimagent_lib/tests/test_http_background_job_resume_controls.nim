import unittest, json, options, asyncdispatch, httpclient, os
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_daemon, background_jobs, background_job_store, project_workspace, assistant_config, assistant_mode_executor]

suite "Passe 105 - HTTP Background Job Resume Controls":
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_restart")
    let sId = "http-restart-session"
    let _ = sm.createSession(sId)
    let daemon = sm.getActiveDaemon()
    daemon.projectWorkspace = some(initProjectWorkspace(sId, "/tmp/test_ws"))
    
    let srv = newAssistantHttpServer(sm, 8096, "127.0.0.1")
    asyncCheck srv.serve()
    
    let client = newAsyncHttpClient()
    
  teardown:
    srv.close()
    client.close()
    removeDir(".nimagent_test_http_restart")
    
  test "test_http_restart_interrupted_job":
    var job = sm.jobStore.enqueueJob(bjkProjectRescan, sId, 100)
    job.status = bjsInterrupted
    sm.jobStore.updateJob(job)
    
    let resp = waitFor client.post("http://127.0.0.1:8096/jobs/" & job.id & "/restart?sessionId=" & sId, "")
    check resp.code == Http200
    let resJson = parseJson(waitFor resp.body)
    check resJson["restartAllowed"].getBool() == true
    check resJson["status"].getStr() == "bjsQueued"
    
    # Start the job
    let startResp = waitFor client.post("http://127.0.0.1:8096/jobs/" & job.id & "/start?sessionId=" & sId, "")
    check startResp.code == Http200
    let startJson = parseJson(waitFor startResp.body)
    check startJson["status"].getStr() == "bjsCompleted"

  test "test_restart_cross_session_denied":
    var job = sm.jobStore.enqueueJob(bjkProjectRescan, sId, 100)
    job.status = bjsInterrupted
    sm.jobStore.updateJob(job)
    
    # attacker session
    let attackerId = "attacker-session"
    discard sm.createSession(attackerId)
    
    let resp = waitFor client.post("http://127.0.0.1:8096/jobs/" & job.id & "/restart?sessionId=" & attackerId, "")
    check resp.code == Http403
    
    let updatedJob = sm.jobStore.getJob(job.id)
    check updatedJob.status == bjsInterrupted
