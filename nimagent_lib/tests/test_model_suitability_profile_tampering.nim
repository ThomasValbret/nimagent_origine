import std/[unittest, json, options, strutils, os]
import ../src/assistant/[assistant_daemon, assistant_config, assistant_mode_executor]
import ../src/providers/[model_capability_profile, model_capability_registry]

suite "Passe 99 - Model Suitability Profile Tampering":
  setup:
    let testDir = ".nimagent_test_tampering"
    createDir(testDir)
    let dotDir = testDir / ".nimagent"
    createDir(dotDir)
    
  teardown:
    removeDir(".nimagent_test_tampering")

  test "test_corrupt_profile_warns_not_crashes":
    let path = ".nimagent_test_tampering" / ".nimagent" / "model_capabilities.json"
    writeFile(path, """{ "profiles": "not an array" }""")
    
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_tampering"
    
    let deps = AssistantExecutionDeps()
    let daemon = newAssistantDaemon(deps, config)
    
    check daemon.deps.modelProfileFound == true
    check daemon.deps.modelProfileCorrupt == true
    check daemon.deps.modelProfileMatchedCurrentModel == false
    check daemon.deps.modelProfile.isNone()
    
  test "test_profile_model_mismatch_is_ignored":
    let path = ".nimagent_test_tampering" / ".nimagent" / "model_capabilities.json"
    writeFile(path, """{ "profiles": [ { "providerName": "lmstudio", "modelName": "crow-9b-heretic-4.6", "overallSafe": true } ] }""")
    
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = ".nimagent_test_tampering"
    config.providerName = "lmstudio"
    config.modelName = "other-model"
    
    let deps = AssistantExecutionDeps()
    let daemon = newAssistantDaemon(deps, config)
    
    check daemon.deps.modelProfileFound == true
    check daemon.deps.modelProfileCorrupt == false
    check daemon.deps.modelProfileMatchedCurrentModel == false
    check daemon.deps.modelProfile.isNone()
