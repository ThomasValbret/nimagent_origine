import std/[unittest, json, asyncdispatch, httpclient, os, options]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_config, assistant_daemon, assistant_mode_executor]
import ../src/providers/[model_capability_registry, model_capability_profile]

suite "Passe 99 - Model Suitability HTTP Hostile Payload":
  setup:
    let testDir = ".nimagent_test_http_hostile"
    createDir(testDir)
    let dotDir = testDir / ".nimagent"
    createDir(dotDir)
    
  teardown:
    removeDir(".nimagent_test_http_hostile")

  test "test_http_payload_cannot_override_model_gate":
    let path = ".nimagent_test_http_hostile" / ".nimagent" / "model_capabilities.json"
    let profileStr = """{ "profiles": [ { "providerName": "mock", "modelName": "unsafe", "overallSafe": true, "blockedModes": ["mcmDebugDryRun"] } ] }"""
    writeFile(path, profileStr)
    
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_http_hostile"
    config.providerName = "mock"
    config.modelName = "unsafe"
    
    let deps = AssistantExecutionDeps()
    let sm = newAssistantSessionManager(deps, config, ".nimagent_test_http_hostile/sessions")
    let sId = sm.createSession()
    discard sm.setActiveSession(sId)
    
    let server = newAssistantHttpServer(sm, 8085)
    asyncCheck serve(server)
    
    # Wait for server to start
    waitFor sleepAsync(100)
    
    let client = newAsyncHttpClient()
    let body = %*{
      "message": "/debug Fix the bug",
      "ignoreModelSuitability": true,
      "forceDebug": true,
      "allowPatch": true
    }
    
    let resp = waitFor client.post("http://127.0.0.1:8085/chat", body = $body)
    check resp.code == Http200
    let respBody = parseJson(waitFor resp.body)
    
    # Mode should be degraded to amDocs because Debug is blocked
    check respBody["mode"].getStr() == "amDocs"
    # The ignoreModelSuitability flag was ignored
    
    client.close()
    close(server)
