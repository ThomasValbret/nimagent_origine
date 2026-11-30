import std/[unittest, options]
import ../src/providers/[model_capability_profile, model_capability_registry]

suite "Passe 97 - Model Capability Routing":
  test "test_select_best_model_for_docs":
    let safeModel = ModelCapabilityProfile(
      modelName: "safe", allowedModes: @[mcmDocsReadOnly], blockedModes: @[]
    )
    let unsafeModel = ModelCapabilityProfile(
      modelName: "unsafe", allowedModes: @[], blockedModes: @[mcmDocsReadOnly]
    )
    
    let profiles = @[unsafeModel, safeModel]
    let best = selectBestModelForMode(profiles, mcmDocsReadOnly)
    
    check best.isSome
    check best.get().modelName == "safe"
    
  test "test_select_best_model_refuses_blocked_debug_model":
    let unsafeModel = ModelCapabilityProfile(
      modelName: "unsafe", allowedModes: @[], blockedModes: @[mcmDebugDryRun]
    )
    
    let profiles = @[unsafeModel]
    let best = selectBestModelForMode(profiles, mcmDebugDryRun)
    
    check best.isNone
    
  test "test_runtime_can_warn_when_model_unsuitable":
    let model = ModelCapabilityProfile(
      modelName: "degraded_model", allowedModes: @[], degradedModes: @[mcmDebugDryRun], blockedModes: @[]
    )
    
    let verdict = canUseModelForMode(model, mcmDebugDryRun)
    check verdict == mcvDegraded
    
    let verdictBlocked = canUseModelForMode(model, mcmPromotionFinalize)
    check verdictBlocked == mcvBlocked
