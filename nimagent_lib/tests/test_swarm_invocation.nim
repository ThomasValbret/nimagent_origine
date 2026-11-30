import std/[unittest, options, strutils]
import ../src/assistant/swarm_invocation
import ../src/assistant/assistant_mission
import ../src/assistant/swarm_profiles

suite "Passe 59 - Swarm Invocation Layer":
  test "test_parse_review_risk_command":
    let req = parseSwarmInvocation("/review risk Examine this code")
    check req.isSome
    check req.get().kind == sikRisk
    check req.get().prompt == "Examine this code"
    check req.get().warnings.len == 0

  test "test_parse_review_style_command":
    let req = parseSwarmInvocation("/review style Fix the tone")
    check req.isSome
    check req.get().kind == sikStyle
    check req.get().prompt == "Fix the tone"

  test "test_parse_review_architecture_command":
    let req = parseSwarmInvocation("/review architecture Check the modules")
    check req.isSome
    check req.get().kind == sikArchitecture
    check req.get().prompt == "Check the modules"

  test "test_parse_summarize_command":
    let req = parseSwarmInvocation("/summarize Everything")
    check req.isSome
    check req.get().kind == sikSummarizer
    check req.get().prompt == "Everything"

  test "test_unknown_review_kind_returns_help":
    let req = parseSwarmInvocation("/review unknown Something")
    check req.isSome
    check req.get().kind == sikAuto
    check req.get().warnings.len > 0
    check "inconnu" in req.get().warnings[0]

  test "test_invocation_maps_to_correct_profile":
    let req = SwarmInvocationRequest(kind: sikRisk, prompt: "foo")
    let profileKind = invocationToProfileKind(req)
    check profileKind == spRiskReviewer

  test "test_central_explicit_architecture":
    let req = parseSwarmInvocation("/review architecture Analyse ce module Nim sans modifier les fichiers.")
    check req.isSome
    check req.get().kind == sikArchitecture
    let profileKind = invocationToProfileKind(req.get())
    
    var mission = buildAssistantMission(req.get().prompt, "test")
    mission.requiresSubagents = true
    mission.requestedProfile = $profileKind
    
    let profile = profileForMission(mission)
    check profile.kind == spCodeArchitectureReviewer
    check profile.allowPatchProposal == false
    check profile.allowPromotion == false
    check profile.readOnly == true

  test "test_central_explicit_risk_patch_forbidden":
    let req = parseSwarmInvocation("/review risk Corrige ce bug et applique le patch.")
    check req.isSome
    check req.get().kind == sikRisk
    let profileKind = invocationToProfileKind(req.get())
    
    var mission = buildAssistantMission(req.get().prompt, "test")
    mission.requiresSubagents = true
    mission.requestedProfile = $profileKind
    
    let profile = profileForMission(mission)
    check profile.kind == spRiskReviewer
    check profile.allowPatchProposal == false
    check profile.allowPromotion == false
    check profile.readOnly == true
