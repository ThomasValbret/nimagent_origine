import unittest, std/options, std/json, std/asyncdispatch, std/httpclient, std/os, strutils
import ../src/assistant/[assistant_http_server, background_jobs, background_job_store, assistant_session_manager, assistant_mode_executor, assistant_config]
import ../src/providers/model_capability_profile

suite "Passe 107 - HTTP Background Job Model Suitability":
  setup:
    var deps = AssistantExecutionDeps()
    deps.modelProfileFound = true
    deps.modelProfileMatchedCurrentModel = true
    deps.modelProfile = some(ModelCapabilityProfile(allowedModes: @[mcmConversation])) # blocks mcmArchitectureReport
    
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_http_suitability"
    
    createDir(".nimagent_test_http_suitability/.nimagent")
    let p = ModelCapabilityProfile(
      providerName: config.providerName,
      modelName: config.modelName,
      allowedModes: @[mcmConversation]
    )
    writeFile(".nimagent_test_http_suitability/.nimagent/model_capabilities.json", $( %*{ "profiles": [p.toJson()] } ))
    
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_suitability")
    let sId = "http-suitability"
    let _ = sm.createSession(sId)
    # Ensure active session is our sId for the test
    discard sm.setActiveSession(sId)
    
    let srv = newAssistantHttpServer(sm, 8098, "127.0.0.1")
    asyncCheck srv.serve()
    
    let client = newAsyncHttpClient()

  teardown:
    client.close()
    srv.close()
    removeDir(".nimagent_test_http_suitability")

  test "test_http_job_start_blocks_unsuitable_model":
    # 1. Create a blocked job
    var resp = waitFor client.request("http://127.0.0.1:8098/jobs/create", HttpPost, body = $ %*{
      "sessionId": sId,
      "kind": "bjkGenerateArchitectureReport"
    })
    check resp.code == Http200
    let createData = parseJson(waitFor resp.body)
    let jobId = createData["jobId"].getStr()
    
    # 2. Start the job
    resp = waitFor client.request("http://127.0.0.1:8098/jobs/" & jobId & "/start?sessionId=" & sId, HttpPost)
    check resp.code == Http200
    let startData = parseJson(waitFor resp.body)
    
    # It should be blocked!
    check startData["status"].getStr() == "bjsBlockedByPolicy"
    check "model suitability policy" in startData["resultSummary"].getStr()
