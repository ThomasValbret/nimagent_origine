import std/[unittest, json, options, strutils]
import ../src/assistant/[assistant_session_manager, cockpit_status_render, assistant_config, assistant_mode_executor]
import ../src/providers/model_capability_profile

suite "Passe 98 - Model Suitability HTTP Status":
  test "test_cockpit_status_shows_model_capability_badges":
    var deps = AssistantExecutionDeps()
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "safe", overallSafe: true, allowedModes: @[mcmDocsReadOnly], blockedModes: @[mcmDebugDryRun]
    )
    deps.modelProfile = some(profile)
    
    var config = getDefaultAssistantConfig()
    var sm = newAssistantSessionManager(deps, config, ".nimagent/sessions_test_http")
    let sessionId = sm.createSession()
    
    let j = renderCockpitStatusJson(sm, sessionId)
    
    check j.hasKey("capability")
    check j["capability"]["readOnly"].getStr() == "OK"
    check j["capability"]["debugDryRun"].getStr() == "Blocked"
    check j["capability"]["overallSafe"].getBool() == true
