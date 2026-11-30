import std/[unittest, options]
import ../src/assistant/assistant_mission
import ../src/assistant/assistant_runtime_adapter
import ../src/contextual_safety_runtime/contextual_safety_runtime

suite "Assistant Runtime Adapter (Passe 28)":
  setup:
    let basePolicy = AssistantMissionPolicy(
      allowMemoryRead: true,
      allowMemoryWriteCandidate: false,
      allowFilesystemRead: false,
      allowPatchPipeline: false,
      allowExternalNetwork: false,
      allowSubagents: false,
      maxToolCalls: 5,
      maxIterations: 3
    )

  test "test_conversation_mode_no_patch_tools":
    let mission = buildAssistantMission("salut", "m1")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check plan.runtimeKind == arkMemoryAssisted
    check plan.contextualConfig.allowPatchProposal == false
    check plan.contextualConfig.allowPromotion == false
    check plan.requiredEvidence.len == 0

  test "test_research_mode_allows_memory_but_no_patch":
    let mission = buildAssistantMission("recherche sur internet", "m1")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check plan.runtimeKind == arkResearchContext
    check plan.contextualConfig.allowPatchProposal == false

  test "test_docs_mode_allows_file_read_but_no_patch":
    let mission = buildAssistantMission("analyse ce document", "m1")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check plan.runtimeKind == arkDocumentContext
    check plan.contextualConfig.allowPatchProposal == false
    check "fs_read" in plan.toolGroups
    check "raw_view" in plan.requiredEvidence

  test "test_code_mode_allows_context_views_but_no_promotion":
    let mission = buildAssistantMission("implémente la fonction tri", "m1")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check plan.runtimeKind == arkPatchDryRun
    check plan.contextualConfig.allowPatchProposal == true
    check plan.contextualConfig.allowPromotion == false
    check plan.contextualConfig.allowSandboxApply == false

  test "test_debug_mode_allows_patch_dry_run_only":
    let mission = buildAssistantMission("corrige ce bug", "m1")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check plan.runtimeKind == arkSandboxDryRun
    check plan.contextualConfig.allowPatchProposal == true
    check plan.contextualConfig.allowPromotion == false
    check plan.contextualConfig.allowSandboxApply == true
    check plan.requiredEvidence.len > 0
    check plan.requiredEvidence[0] == "raw_view"

  test "test_personal_memory_mode_uses_memory_candidate_not_raw_write":
    let mission = buildAssistantMission("rappelle-toi que je préfère les réponses courtes", "m1")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check plan.runtimeKind == arkMemoryAssisted
    check plan.contextualConfig.allowPatchProposal == false
    check policy.allowMemoryWriteCandidate == true
    check "memory_write" in plan.toolGroups
    # By default, MemoryWriteCandidate will be used, not a direct memory injection tool.
    # We simulate this behavior at the policy level for now.

  test "test_unknown_mode_is_conservative":
    let mission = buildAssistantMission("fais quelque chose", "m1")
    let policy = buildMissionPolicy(mission.mode)
    let plan = buildAssistantRuntimePlan(mission, policy)
    
    check plan.runtimeKind == arkMemoryAssisted
    check plan.contextualConfig.allowPatchProposal == false
    check plan.contextualConfig.allowPromotion == false

  test "test_assistant_policy_never_enables_promotion_by_default":
    for mode in [amConversation, amResearch, amWriting, amPlanning, amDocs, amAdmin, amCode, amDebug, amPersonalMemory, amProjectAssistant, amUnknown]:
      let p = buildMissionPolicy(mode)
      let mission = AssistantMission(mode: mode, userPrompt: "dummy")
      let plan = buildAssistantRuntimePlan(mission, p)
      check plan.contextualConfig.allowPromotion == false
