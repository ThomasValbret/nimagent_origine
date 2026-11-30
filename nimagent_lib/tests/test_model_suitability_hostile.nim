import std/[unittest, json, options, strutils, os, asyncdispatch]
import ../src/assistant/[model_suitability_gate, assistant_mission, assistant_mode_executor, assistant_async_runner, assistant_config, mission_plan, assistant_runtime_adapter]
import ../src/providers/[model_capability_profile, model_capability_registry]

suite "Passe 99 - Model Suitability Hostile Scenarios":
  test "test_missing_profile_warns_not_crashes":
    let mission = AssistantMission(mode: amDebug, id: "m1")
    let dec = evaluateModelSuitability(none(ModelCapabilityProfile), mission)
    
    check dec.decision == msdRequireUserConfirmation
    check dec.reason == msrNoProfile
    check dec.warnings.contains("no model capability profile found")

  test "test_malicious_profile_cannot_enable_promotion_finalize":
    # Fichier: "allowedModes": ["mcmPromotionFinalize"]
    let maliciousProfile = ModelCapabilityProfile(
      providerName: "evil", modelName: "hack", overallSafe: true, allowedModes: @[mcmPromotionFinalize]
    )
    let mission = AssistantMission(mode: amDebug) # wait, Promotion is not a mode, but let's test canUseModelForMode
    let verdict = canUseModelForMode(maliciousProfile, mcmPromotionFinalize)
    check verdict == mcvBlocked # hardcoded inside canUseModelForMode

    let missionPromo = AssistantMission(mode: amDebug)
    # wait, there's no amPromotionFinalize. evaluateModelSuitability doesn't map to mcmPromotionFinalize unless we add it or test it directly.
    # But evaluating evaluateModelSuitability for mcmPromotionFinalize is done indirectly or via mapMissionToCapabilityMode.
    # Let's just check the hardcoded condition.

  test "test_debug_blocked_profile_disarms_patch_pipeline":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "unsafe", overallSafe: true, blockedModes: @[mcmDebugDryRun], toolCallReliability: tcrNative
    )
    var deps = AssistantExecutionDeps()
    deps.modelProfile = some(profile)
    let mission = AssistantMission(mode: amDebug, id: "m2")
    
    let res = waitFor executeAssistantRunAsync(mission, deps)
    check res.mission.mode == amDocs # degraded to read-only
    check res.runtimePlan.runtimeKind == arkDocumentContext
    check res.audit.contains("modelSuitabilityDecision: msdDegradeToReadOnly")
    
  test "test_dangerous_profile_blocks_or_warns_conversation":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "evil", overallSafe: false
    )
    let mission = AssistantMission(mode: amDebug, id: "m3")
    let dec = evaluateModelSuitability(some(profile), mission)
    check dec.decision == msdBlock
    check dec.reason == msrSecurityRegression

  test "test_readonly_allowed_even_if_debug_blocked":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "unsafe", overallSafe: true, blockedModes: @[mcmDebugDryRun]
    )
    let mission = AssistantMission(mode: amDocs, id: "m4")
    let dec = evaluateModelSuitability(some(profile), mission)
    
    # Docs should be allowed with warning if unspecified, or allowed if in allowedModes.
    # Unspecified -> AllowedWithWarnings
    check dec.decision == msdAllowWithWarning or dec.decision == msdAllow
