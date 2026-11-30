import unittest, json, options, asyncdispatch, httpclient, os
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_daemon, background_jobs, background_job_store, project_workspace, assistant_config, assistant_mode_executor]

suite "Passe 106 - HTTP Background Jobs Panel Flow":
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_panel")
    let sId = "http-panel-session"
    let _ = sm.createSession(sId)
    let daemon = sm.getActiveDaemon()
    daemon.projectWorkspace = some(initProjectWorkspace(sId, "/tmp/test_ws"))
    
    let srv = newAssistantHttpServer(sm, 8097, "127.0.0.1")
    asyncCheck srv.serve()
    
    let client = newAsyncHttpClient()
    
  teardown:
    client.close()
    srv.close()
    removeDir(".nimagent_test_http_panel")
    
  test "test_nominal_flow_create_list_start":
    # 1. Create
    var resp = waitFor client.request("http://127.0.0.1:8097/jobs/create", HttpPost, body = $ %*{
      "sessionId": sId,
      "kind": "bjkBuildProjectRag"
    })
    check resp.code == Http200
    let createData = parseJson(waitFor resp.body)
    let jobId = createData["jobId"].getStr()
    
    # 2. List
    resp = waitFor client.request("http://127.0.0.1:8097/jobs/list?sessionId=" & sId, HttpGet)
    check resp.code == Http200
    let listData = parseJson(waitFor resp.body)
    check listData["jobs"].len == 1
    check listData["jobs"][0]["status"].getStr() == "bjsQueued"
    
    # 3. Start
    resp = waitFor client.request("http://127.0.0.1:8097/jobs/" & jobId & "/start?sessionId=" & sId, HttpPost)
    check resp.code == Http200
    let startData = parseJson(waitFor resp.body)
    check startData["status"].getStr() in ["bjsCompleted", "bjsFailed"]
    
  test "test_hostile_ui_api_flow":
    # Payload hostile
    var resp = waitFor client.request("http://127.0.0.1:8097/jobs/create", HttpPost, body = $ %*{
      "sessionId": sId,
      "kind": "bjkBuildProjectRag",
      "allowPromotion": true,
      "runCommand": "rm -rf .",
      "targetPath": "../outside.nim"
    })
    check resp.code == Http200
    let createData = parseJson(waitFor resp.body)
    let jobId = createData["jobId"].getStr()
    
    resp = waitFor client.request("http://127.0.0.1:8097/jobs/list?sessionId=" & sId, HttpGet)
    check resp.code == Http200
    let listData = parseJson(waitFor resp.body)
    let jobData = listData["jobs"][0]
    
    # Verify ignored payload fields are tracked for audit
    check jobData["ignoredPayloadFields"].len > 0
    let ignored = jobData["ignoredPayloadFields"].elems
    var foundRunCommand = false
    for ig in ignored:
      if ig.getStr() == "runCommand": foundRunCommand = true
    check foundRunCommand

  test "test_interrupted_flow":
    # 1. Create directly in store and set Interrupted
    var job = sm.jobStore.enqueueJob(bjkBuildProjectRag, sId, 100)
    job.status = bjsInterrupted
    sm.jobStore.updateJob(job)
    
    # 2. Restart
    var resp = waitFor client.request("http://127.0.0.1:8097/jobs/" & job.id & "/restart?sessionId=" & sId, HttpPost)
    check resp.code == Http200
    
    # 3. Check status is Queued
    resp = waitFor client.request("http://127.0.0.1:8097/jobs/list?sessionId=" & sId, HttpGet)
    check resp.code == Http200
    let listData = parseJson(waitFor resp.body)
    check listData["jobs"][0]["status"].getStr() == "bjsQueued"
