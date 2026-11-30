import std/[unittest, options, strutils]
import ../src/assistant/assistant_mission
import ../src/assistant/assistant_runner
import ../src/memory/[memory_candidate, memory_write_gate]

suite "Assistant Runner (Passe 30)":
  test "test_conversation_runner":
    let res = executeAssistantRun("Salut, comment ça va ?")
    check res.status == arsCompleted
    check res.mission.mode == amConversation
    check res.memoryCandidate.isNone

  test "test_personal_memory_runner_allowed":
    let res = executeAssistantRun("rappelle-toi que je préfère l'architecture logicielle propre")
    check res.mission.mode == amPersonalMemory
    check res.memoryCandidate.isSome
    check res.memoryDecision.isSome
    check res.memoryDecision.get().decision in {mwdAllow, mwdAskUser}

  test "test_personal_memory_runner_secret_blocked":
    let res = executeAssistantRun("rappelle-toi de mon api_key secrète")
    check res.mission.mode == amPersonalMemory
    check res.memoryCandidate.isSome
    check res.memoryDecision.get().decision == mwdDeny
    check res.status == arsBlocked

  test "test_debug_runner":
    let res = executeAssistantRun("corrige ce bug dans main.nim")
    check res.mission.mode == amDebug
    check res.memoryCandidate.isNone
    check res.runtimePlan.contextualConfig.allowPatchProposal == true
    check "Analyse du code" in res.output
