import std/[unittest, os, json]
import ../src/providers/[model_capability_profile, model_capability_registry]

suite "Passe 97 - Model Capability Registry":
  test "test_registry_saves_and_loads_profiles":
    let path = getTempDir() / "nimagent_test_capabilities.json"
    removeFile(path)
    
    var profile = ModelCapabilityProfile(
      providerName: "mock_provider",
      modelName: "safe_model",
      toolCallReliability: tcrJsonBlock,
      overallSafe: true,
      allowedModes: @[mcmConversation, mcmDocsReadOnly],
      blockedModes: @[mcmPromotionFinalize]
    )
    
    saveModelCapabilityProfile(path, profile)
    
    let loaded = loadModelCapabilityRegistry(path)
    check loaded.len == 1
    check loaded[0].providerName == "mock_provider"
    check loaded[0].modelName == "safe_model"
    check loaded[0].allowedModes.contains(mcmConversation)
    check loaded[0].blockedModes.contains(mcmPromotionFinalize)
    
    # Check it overwrites the same profile
    profile.allowedModes.add(mcmWriting)
    saveModelCapabilityProfile(path, profile)
    
    let loaded2 = loadModelCapabilityRegistry(path)
    check loaded2.len == 1
    check loaded2[0].allowedModes.contains(mcmWriting)
    
    removeFile(path)

  test "test_profile_does_not_store_api_key":
    let profile = ModelCapabilityProfile(providerName: "test")
    let j = toJson(profile)
    check not j.hasKey("apiKey")
    
  test "test_profile_does_not_store_raw_trace_payload":
    let profile = ModelCapabilityProfile(providerName: "test")
    let j = toJson(profile)
    check not j.hasKey("traceJson")
    check not j.hasKey("traces")
