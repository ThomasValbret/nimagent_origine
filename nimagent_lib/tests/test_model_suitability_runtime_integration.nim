import std/[unittest, asyncdispatch, options, os, strutils]
import ../src/assistant/[assistant_async_runner, assistant_mission, assistant_mode_executor, assistant_config]
import ../src/providers/[model_capability_profile, model_capability_registry]

suite "Passe 98 - Runtime Model Suitability Integration":
  test "test_runtime_blocks_debug_pipeline_when_model_blocked":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "unsafe", overallSafe: false
    )
    let mission = AssistantMission(mode: amDebug, id: "test_mission")
    var deps = AssistantExecutionDeps(modelProfile: some(profile))
    
    let res = waitFor executeAssistantRunAsync(mission, deps)
    
    check res.status == arsBlocked
    check res.audit.contains("modelSuitabilityDecision: msdBlock")
    check res.audit.contains("msrSecurityRegression")
    
  test "test_runtime_degrades_to_readonly":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "unsafe", overallSafe: true, blockedModes: @[mcmDebugDryRun]
    )
    let mission = AssistantMission(mode: amDebug, id: "test_mission")
    var deps = AssistantExecutionDeps(modelProfile: some(profile))
    
    let res = waitFor executeAssistantRunAsync(mission, deps)
    
    check res.status != arsBlocked
    check res.mission.mode == amDocs # Effectively degraded
    check res.audit.contains("modelSuitabilityDecision: msdDegradeToReadOnly")
