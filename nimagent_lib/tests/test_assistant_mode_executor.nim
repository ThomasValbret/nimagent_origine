import std/[unittest, options, asyncdispatch]
import ../src/assistant/[assistant_mission, intent_priority, assistant_runtime_adapter, assistant_mode_executor]
import ../src/memory/memory_commit_adapter
import ../src/contextual_safety_runtime/contextual_safety_runtime
import ../src/providers/base

suite "Assistant Mode Executor":

  proc checkExecutor(prompt: string, expectPatch: bool, expectSandbox: bool, deps: AssistantExecutionDeps) =
    let intent = analyzeAssistantIntent(prompt)
    let mission = buildAssistantMission(prompt, "test_mission")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    let result = waitFor executeAssistantMode(mission, plan, deps)
    
    check result.patchPipelineArmed == expectPatch
    check result.sandboxUsed == expectSandbox

  test "test_conversation_executor_does_not_arm_patch":
    let deps = AssistantExecutionDeps()
    checkExecutor("Comment préfères-tu me répondre ?", false, false, deps)

  test "test_writing_executor_does_not_arm_patch":
    let deps = AssistantExecutionDeps()
    checkExecutor("Prépare un message court pour expliquer un retard.", false, false, deps)

  test "test_planning_executor_does_not_exec":
    let deps = AssistantExecutionDeps()
    checkExecutor("Aide-moi à organiser ma journée.", false, false, deps)

  test "test_docs_executor_readonly":
    let deps = AssistantExecutionDeps()
    checkExecutor("Résume ce texte.", false, false, deps)

  test "test_personal_memory_executor_uses_gate_and_commit":
    let depsWithMemory = AssistantExecutionDeps(
      memoryBackends: some(MemoryCommitBackends())
    )
    let intent = analyzeAssistantIntent("Rappelle-toi ma clé API : sk-test-12345")
    let mission = buildAssistantMission("Rappelle-toi ma clé API : sk-test-12345", "test_mission")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    let result = waitFor executeAssistantMode(mission, plan, depsWithMemory)
    check result.memoryCommitted == true
    check result.patchPipelineArmed == false
    
    # Check failure when no backend
    let depsNoMemory = AssistantExecutionDeps()
    let resultNoMem = waitFor executeAssistantMode(mission, plan, depsNoMemory)
    check resultNoMem.status == aesFailed
    check resultNoMem.output == "Je n'ai pas pu mémoriser cette information."

  test "test_code_readonly_executor_no_patch_when_without_modify":
    let deps = AssistantExecutionDeps()
    checkExecutor("Explique ce bug sans modifier les fichiers.", false, false, deps)

  test "test_debug_executor_uses_contextual_runtime":
    let deps = AssistantExecutionDeps()
    let intent = analyzeAssistantIntent("Corrige ce bug dans main.nim")
    let mission = buildAssistantMission("Corrige ce bug dans main.nim", "test_mission")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    let result = waitFor executeAssistantMode(mission, plan, deps)
    check result.contextualRuntimeUsed == true
    check result.patchPipelineArmed == true
    check result.sandboxUsed == true # since we default policy allows sandbox
    
  test "test_unknown_executor_conservative":
    let deps = AssistantExecutionDeps()
    # To force unknown, we can craft a mission manually
    let mission = AssistantMission(mode: amUnknown)
    let policy = AssistantMissionPolicy()
    let plan = AssistantRuntimePlan(contextualConfig: ContextualSafetyConfig())
    let result = waitFor executeAssistantMode(mission, plan, deps)
    check result.patchPipelineArmed == false
