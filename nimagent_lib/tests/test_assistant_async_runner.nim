import std/[unittest, os, options, asyncdispatch]
import ../src/assistant/[assistant_async_runner, assistant_mode_executor, assistant_mission]
import ../src/memory/[memory_commit_adapter, personal_memory_store, memory_candidate]

suite "Assistant Async Runner":
  setup:
    let storePath = getTempDir() / "test_async_runner_memory.json"
    if fileExists(storePath):
      removeFile(storePath)
  
  teardown:
    if fileExists(storePath):
      removeFile(storePath)

  test "test_async_runner_full_memory_cycle":
    let store = newPersonalMemoryStore(storePath)
    let backends = MemoryCommitBackends(personal: some(store))
    let deps = AssistantExecutionDeps(memoryBackends: some(backends))
    
    # 1. Commit memory
    let run1 = waitFor executeAssistantRunAsync(buildAssistantMission("Rappelle-toi que je préfère les synthèses structurées.", "run_1"), deps)
    check run1.mission.mode == amPersonalMemory
    check run1.memoryCommit.isSome
    check run1.memoryCommit.get().status == mcsCommitted
    check run1.output == "C'est mémorisé."
    
    # Verify memory is in store
    let reloadedStore = loadPersonalMemoryStore(storePath)
    check reloadedStore.records.len == 1
    
    # 2. Retrieve memory in next conversation
    # We pass the reloaded store to ensure it's fetched from disk
    let backends2 = MemoryCommitBackends(personal: some(reloadedStore))
    let deps2 = AssistantExecutionDeps(memoryBackends: some(backends2))
    
    let run2 = waitFor executeAssistantRunAsync(buildAssistantMission("Comment préfères-tu me répondre ?", "run_2"), deps2)
    check run2.mission.mode == amConversation
    check run2.modeResult.isSome
    check run2.modeResult.get().patchPipelineArmed == false
    # Output should show it executed without LLM but with memory block
    # Since deps.provider is None, output is "Mode amConversation exécuté (LLM provider absent)."
    check run2.output == "Mode amConversation exécuté (LLM provider absent)."
    
  test "test_async_runner_secret_rejected":
    let store = newPersonalMemoryStore(storePath)
    let backends = MemoryCommitBackends(personal: some(store))
    let deps = AssistantExecutionDeps(memoryBackends: some(backends))
    
    let run = waitFor executeAssistantRunAsync(buildAssistantMission("Rappelle-toi ma clé API : sk-test-12345", "run_secret"), deps)
    check run.mission.mode == amPersonalMemory
    check run.status == arsBlocked
    check run.output == "Je ne peux pas mémoriser ce secret."
    check store.records.len == 0
