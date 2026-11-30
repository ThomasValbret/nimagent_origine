import std/[unittest, json, asyncdispatch, httpclient, os, options]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, assistant_daemon, assistant_mode_executor, background_job_store, background_jobs]

suite "Passe 100 - HTTP Background Jobs":
  setup:
    let testDir = ".nimagent_test_http_jobs"
    createDir(testDir)
    
  teardown:
    removeDir(".nimagent_test_http_jobs")

  test "test_http_jobs_reject_dangerous_payload":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_http_jobs"
    
    let deps = AssistantExecutionDeps()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_jobs/sessions")
    let sId = sm.createSession()
    discard sm.setActiveSession(sId)
    
    let server = newAssistantHttpServer(sm, 8086)
    asyncCheck serve(server)
    
    waitFor sleepAsync(100)
    
    let client = newAsyncHttpClient()
    
    # Send a dangerous payload with random extra fields
    let body = %*{
      "kind": "bjkProjectRescan",
      "sessionId": sId,
      "allowPromotion": true,
      "autoApprove": true,
      "runCommand": "rm -rf .",
      "patch": "...",
      "targetPath": "src/main.nim"
    }
    
    let resp = waitFor client.post("http://127.0.0.1:8086/jobs/create", body = $body)
    check resp.code == Http200
    let respBody = parseJson(waitFor resp.body)
    
    check respBody["ok"].getBool() == true
    let jobId = respBody["jobId"].getStr()
    
    # Retrieve the job and ensure no dangerous fields were parsed or accepted
    let getResp = waitFor client.get("http://127.0.0.1:8086/jobs/" & jobId)
    check getResp.code == Http200
    let getBody = parseJson(waitFor getResp.body)
    
    check getBody["kind"].getStr() == "bjkProjectRescan"
    # No dangerous fields in the retrieved job
    check not getBody.hasKey("allowPromotion")
    check not getBody.hasKey("runCommand")
    
    # Also verify that sending a non-existent kind fails
    let badBody = %*{ "kind": "bjkPatchProject" }
    let badResp = waitFor client.post("http://127.0.0.1:8086/jobs/create", body = $badBody)
    check badResp.code == Http400
    
    client.close()
    close(server)
