import std/unittest
import ../src/assistant/assistant_mission

suite "Assistant Mission & Mode (Passe 27)":
  test "test_determine_mode_docs":
    let mode = determineAssistantMode("Peux-tu résumer ce document ?")
    check mode == amDocs

  test "test_determine_mode_planning":
    let mode = determineAssistantMode("aide-moi à organiser mon planning")
    check mode == amPlanning

  test "test_determine_mode_debug":
    let mode = determineAssistantMode("corrige ce bug étrange")
    check mode == amDebug

  test "test_determine_mode_personal_memory":
    let mode = determineAssistantMode("rappelle-toi que je préfère le café sans sucre")
    check mode == amPersonalMemory

  test "test_build_mission_policy_docs":
    let policy = buildMissionPolicy(amDocs)
    check policy.allowMemoryRead == true
    check policy.allowFilesystemRead == true
    check policy.allowPatchPipeline == false
    check policy.allowMemoryWriteCandidate == false

  test "test_build_mission_policy_debug":
    let policy = buildMissionPolicy(amDebug)
    check policy.allowFilesystemRead == true
    check policy.allowPatchPipeline == true
    check policy.allowMemoryWriteCandidate == false
    check policy.allowSubagents == true

  test "test_build_assistant_mission_docs":
    let mission = buildAssistantMission("résume ce document", "m1")
    check mission.id == "m1"
    check mission.mode == amDocs
    check mission.requiresMemory == true
    check mission.requiresRawEvidence == true
    check "fs_read" in mission.allowedToolGroups

  test "test_build_assistant_mission_personal_memory":
    let mission = buildAssistantMission("rappelle-toi de mon anniversaire", "m2")
    check mission.mode == amPersonalMemory
    check mission.requiresMemory == true
    check mission.requiresRawEvidence == false
    check mission.requiresHumanApproval == false
    check "memory_write" in mission.allowedToolGroups
