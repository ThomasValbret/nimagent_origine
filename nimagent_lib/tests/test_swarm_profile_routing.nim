import std/[unittest, options]
import ../src/assistant/[assistant_mission, swarm_profiles]

suite "Passe 58 - Swarm Profile Routing":

  test "test_profile_routing_document_analysis":
    let mission = AssistantMission(mode: amDocs, userPrompt: "Analyse ce document en profondeur s'il te plait.")
    let profile = profileForMission(mission)
    check profile.kind == spDocumentAnalyst
    check profile.routingReason.len > 0
    
  test "test_profile_routing_risk_review":
    let mission = AssistantMission(mode: amDocs, userPrompt: "Quels sont les risques de ce projet ?")
    let profile = profileForMission(mission)
    check profile.kind == spRiskReviewer
    
  test "test_profile_routing_style_review":
    let mission = AssistantMission(mode: amDocs, userPrompt: "Relis le ton de ce message avant que je l'envoie.")
    let profile = profileForMission(mission)
    check profile.kind == spStyleReviewer
    
  test "test_profile_routing_code_architecture":
    let mission = AssistantMission(mode: amDocs, userPrompt: "Analyse l'architecture de ce module.")
    let profile = profileForMission(mission)
    check profile.kind == spCodeArchitectureReviewer
    
  test "test_profile_routing_research_critic":
    let mission = AssistantMission(mode: amDocs, userPrompt: "Critique cette recherche.")
    let profile = profileForMission(mission)
    check profile.kind == spResearchCritic
    
  test "test_simple_writing_does_not_trigger_style_reviewer":
    let mission = AssistantMission(mode: amWriting, userPrompt: "Prépare un message court.")
    # This won't trigger style reviewer because the keywords aren't there.
    # Note: AssistantAsyncRunner only uses profileForMission if requiresSubagents is true or mode is amDocs.
    # But even if we call it, it shouldn't match StyleReviewer.
    let profile = profileForMission(mission)
    check profile.kind != spStyleReviewer
    check profile.kind == spUnknown

  test "test_explicit_architecture_review":
    # The central test requested
    let mission = AssistantMission(mode: amDocs, userPrompt: "Analyse l'architecture de ce module Nim sans modifier les fichiers.")
    let profile = profileForMission(mission)
    check profile.kind == spCodeArchitectureReviewer
    check profile.allowPatchProposal == false
    check profile.allowPromotion == false
