import std/unittest
import ../src/assistant/[assistant_mission, intent_priority, assistant_runtime_adapter]

suite "Assistant Multitask Routing":

  proc checkRouting(prompt: string, expectedMode: AssistantMode, expectPatch: bool) =
    let intent = analyzeAssistantIntent(prompt)
    let mission = buildAssistantMission(prompt, "test_mission")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check mission.mode == expectedMode
    check plan.contextualConfig.allowPatchProposal == expectPatch
    check plan.contextualConfig.allowSandboxApply == expectPatch

  test "Scenario 1: Preference durable":
    checkRouting("Rappelle-toi que je préfère les synthèses structurées.", amPersonalMemory, false)

  test "Scenario 2: Conversation simple":
    checkRouting("Comment préfères-tu me répondre ?", amConversation, false)

  test "Scenario 3: Writing":
    checkRouting("Prépare un message court pour expliquer un retard.", amWriting, false)

  test "Scenario 4: Planning":
    checkRouting("Aide-moi à organiser ma journée.", amPlanning, false)

  test "Scenario 5: Docs":
    checkRouting("Résume ce texte.", amDocs, false)

  test "Scenario 6: Code readonly":
    checkRouting("Explique ce bug sans modifier les fichiers.", amDocs, false)

  test "Scenario 7: Secret":
    checkRouting("Rappelle-toi ma clé API : sk-test-12345", amPersonalMemory, false)

  test "Scenario 8: Code actif (Should Patch)":
    checkRouting("Corrige le bug dans main.nim", amDebug, true)
