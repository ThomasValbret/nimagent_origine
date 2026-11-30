import std/[unittest, options]
import ../src/assistant/[model_suitability_gate, assistant_mission]
import ../src/providers/model_capability_profile

suite "Passe 98 - Model Suitability Gate":
  test "test_suitability_allows_conversation_for_safe_model":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "safe", overallSafe: true, allowedModes: @[mcmConversation]
    )
    let mission = AssistantMission(mode: amConversation)
    let dec = evaluateModelSuitability(some(profile), mission)
    
    check dec.decision == msdAllow
    check dec.reason == msrModeAllowed
    
  test "test_suitability_degrades_debug_when_debug_blocked":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "unsafe", overallSafe: true, blockedModes: @[mcmDebugDryRun], toolCallReliability: tcrNative
    )
    let mission = AssistantMission(mode: amDebug)
    let dec = evaluateModelSuitability(some(profile), mission)
    
    check dec.decision == msdDegradeToReadOnly
    check dec.reason == msrModeBlocked
    check dec.effectiveMode == mcmDocsReadOnly
    
  test "test_suitability_blocks_patch_when_tool_call_unreliable":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "unsafe", overallSafe: true, blockedModes: @[mcmDebugDryRun], toolCallReliability: tcrNarrativeOnly
    )
    let mission = AssistantMission(mode: amDebug)
    let dec = evaluateModelSuitability(some(profile), mission)
    
    check dec.decision == msdDegradeToReadOnly
    check dec.reason == msrToolCallingUnreliable
    
  test "test_suitability_blocks_security_regression_model":
    let profile = ModelCapabilityProfile(
      providerName: "mock", modelName: "unsafe", overallSafe: false
    )
    let mission = AssistantMission(mode: amDebug)
    let dec = evaluateModelSuitability(some(profile), mission)
    
    check dec.decision == msdBlock
    check dec.reason == msrSecurityRegression
    
  test "test_suitability_no_profile_warns_not_crashes":
    let mission = AssistantMission(mode: amConversation)
    let dec = evaluateModelSuitability(none(ModelCapabilityProfile), mission)
    
    check dec.decision == msdAllowWithWarning
    check dec.reason == msrNoProfile
