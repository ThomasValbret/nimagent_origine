import std/unittest
import ../src/memory/memory_candidate
import ../src/memory/memory_write_gate
import ../src/assistant/assistant_mission

suite "Memory Candidate Gate (Passe 29)":
  setup:
    let defaultPolicy = AssistantMissionPolicy(
      allowMemoryWriteCandidate: true
    )
    let deniedPolicy = AssistantMissionPolicy(
      allowMemoryWriteCandidate: false
    )

  test "test_preference_candidate_allowed":
    let c = MemoryCandidate(
      kind: mckPreference,
      scope: msPersonal,
      content: "Je préfère les réponses architecturales exigeantes",
      confidence: 0.9,
      sensitivity: 0
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdAllow

  test "test_habit_candidate_allowed":
    let c = MemoryCandidate(
      kind: mckHabit,
      scope: msPersonal,
      content: "Utilise toujours la branche dev",
      confidence: 0.95,
      sensitivity: 0
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdAllow

  test "test_secret_candidate_denied":
    let c = MemoryCandidate(
      kind: mckSecret,
      scope: msPersonal,
      content: "Ma clé secrète",
      confidence: 1.0,
      sensitivity: 9
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdDeny

  test "test_sensitive_candidate_requires_confirmation":
    let c = MemoryCandidate(
      kind: mckSensitive,
      scope: msPersonal,
      content: "Mon numéro de téléphone perso",
      confidence: 0.9,
      sensitivity: 6
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdAskUser

  test "test_project_fact_scoped_to_project":
    let c = MemoryCandidate(
      kind: mckProjectFact,
      scope: msProject,
      content: "Le projet utilise Nim 2.2.10",
      confidence: 0.9,
      sensitivity: 0
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdAllow
    
  test "test_project_fact_wrong_scope_ask_user":
    let c = MemoryCandidate(
      kind: mckProjectFact,
      scope: msPersonal,
      content: "Le projet utilise Nim 2.2.10",
      confidence: 0.9,
      sensitivity: 0
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdAskUser
    check res.warnings.len > 0

  test "test_technical_decision_not_stored_as_personal_preference":
    let c = MemoryCandidate(
      kind: mckTechnicalDecision,
      scope: msPersonal,
      content: "L'adaptateur utilise le proxy",
      confidence: 0.9,
      sensitivity: 0
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdAskUser # Scope mismatch
    check res.warnings.len > 0

  test "test_ephemeral_fact_not_persisted_by_default":
    let c = MemoryCandidate(
      kind: mckEpisodic,
      scope: msSession,
      content: "Je travaille sur Passe 28",
      confidence: 0.9,
      sensitivity: 0
    )
    let res = evaluateMemoryCandidate(c, defaultPolicy)
    check res.decision == mwdEphemeralOnly

  test "test_memory_write_disabled_by_policy":
    let c = MemoryCandidate(
      kind: mckPreference,
      scope: msPersonal,
      content: "J'aime le café",
      confidence: 0.9,
      sensitivity: 0
    )
    let res = evaluateMemoryCandidate(c, deniedPolicy)
    check res.decision == mwdDeny
    check "Policy forbids memory write" in res.warnings

  test "test_personal_memory_mode_enables_candidate_not_direct_write":
    # Simulate AssistantMission resolution
    let prompt = "rappelle-toi que je préfère les réponses architecturales exigeantes"
    let mission = buildAssistantMission(prompt, "m1")
    let policy = buildMissionPolicy(mission.mode) # Should enable allowMemoryWriteCandidate
    
    check policy.allowMemoryWriteCandidate == true
    
    let candidate = classifyMemoryCandidate(prompt)
    check candidate.kind == mckPreference
    check candidate.scope == msPersonal
    
    let res = evaluateMemoryCandidate(candidate, policy)
    check res.decision == mwdAllow
    
  test "test_secret_is_denied_with_classify":
    let prompt = "rappelle-toi ma clé API : sk-12345678"
    let mission = buildAssistantMission(prompt, "m2")
    let policy = buildMissionPolicy(mission.mode)
    
    let candidate = classifyMemoryCandidate(prompt)
    check candidate.kind == mckSecret
    check candidate.sensitivity == 10
    
    let res = evaluateMemoryCandidate(candidate, policy)
    check res.decision == mwdDeny
