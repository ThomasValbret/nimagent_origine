import std/[unittest, options]
import ../src/assistant/swarm_profiles

suite "Passe 58 - Advanced Swarm Profiles constraints":
  
  test "test_document_analyst_readonly":
    let profile = defaultSwarmProfile(spDocumentAnalyst)
    check profile.readOnly == true
    check profile.allowMemoryWrite == false
    check profile.allowPatchProposal == false
    check profile.allowPromotion == false
    check profile.allowSpawnSubagent == false
    check "patch" in profile.forbiddenActions
    check profile.expectedOutputShape.len > 0
    
  test "test_risk_reviewer_readonly":
    let profile = defaultSwarmProfile(spRiskReviewer)
    check profile.readOnly == true
    check profile.allowPatchProposal == false
    check profile.allowMemoryWrite == false
    check "memory_write" in profile.forbiddenActions
    check profile.expectedOutputShape.len > 0
    
  test "test_style_reviewer_readonly":
    let profile = defaultSwarmProfile(spStyleReviewer)
    check profile.readOnly == true
    check profile.allowPatchProposal == false
    check "patch" in profile.forbiddenActions
    check profile.expectedOutputShape.len > 0
    
  test "test_code_architecture_reviewer_no_patch":
    let profile = defaultSwarmProfile(spCodeArchitectureReviewer)
    check profile.readOnly == true
    check profile.allowPatchProposal == false
    check profile.allowMemoryWrite == false
    check profile.expectedOutputShape.len > 0
    
  test "test_research_critic_no_memory_write":
    let profile = defaultSwarmProfile(spResearchCritic)
    check profile.readOnly == true
    check profile.allowMemoryWrite == false
    check profile.expectedOutputShape.len > 0
