import std/[unittest, strutils]
import ../src/assistant/[swarm_profiles, assistant_mission]

suite "Passe 54 - Swarm Profiles Pack":

  test "test_critic_profile_readonly":
    let p = defaultSwarmProfile(spCritic)
    check p.readOnly == true
    check p.allowMemoryWrite == false
    check p.allowPatchProposal == false
    check p.allowPromotion == false
    check p.allowSpawnSubagent == false
    check "patch" in p.forbiddenActions

  test "test_summarizer_profile_readonly":
    let p = defaultSwarmProfile(spSummarizer)
    check p.readOnly == true
    check p.allowPatchProposal == false

  test "test_hypothesis_checker_profile_readonly":
    let p = defaultSwarmProfile(spHypothesisChecker)
    check p.readOnly == true
    check p.systemPrompt.contains("Conclusion")
    check p.systemPrompt.contains("Preuves")

  test "test_code_reviewer_has_no_patch_tools":
    let p = defaultSwarmProfile(spCodeReadOnlyReviewer)
    check p.readOnly == true
    check p.allowPatchProposal == false
    check "patch" in p.forbiddenActions
    check p.systemPrompt.contains("ne proposez jamais de patchs applicables directement")

  test "test_planning_reviewer_has_no_promotion":
    let p = defaultSwarmProfile(spPlanningReviewer)
    check p.allowPromotion == false
    check p.allowSpawnSubagent == false

  test "test_profile_for_docs_summary":
    let m = AssistantMission(userPrompt: "Résume ce document", mode: amDocs)
    let p = profileForMission(m)
    check p.kind == spSummarizer

  test "test_profile_for_code_readonly":
    let m = AssistantMission(userPrompt: "Fais une revue de code sans modifier", mode: amCode)
    let p = profileForMission(m)
    check p.kind == spCodeReadOnlyReviewer
    check p.allowPatchProposal == false

  test "test_profile_for_planning_critique":
    let m = AssistantMission(userPrompt: "Valide ce plan de travail", mode: amPlanning)
    let p = profileForMission(m)
    check p.kind == spPlanningReviewer

  test "test_no_profile_allows_memory_write_by_default":
    for kind in [spCritic, spSummarizer, spHypothesisChecker, spCodeReadOnlyReviewer, spPlanningReviewer]:
      let p = defaultSwarmProfile(kind)
      check p.allowMemoryWrite == false

  test "test_no_profile_allows_recursive_spawn":
    for kind in [spCritic, spSummarizer, spHypothesisChecker, spCodeReadOnlyReviewer, spPlanningReviewer]:
      let p = defaultSwarmProfile(kind)
      check p.allowSpawnSubagent == false
