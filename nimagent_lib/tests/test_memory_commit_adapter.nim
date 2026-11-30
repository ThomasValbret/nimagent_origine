import std/[unittest, options, strutils]
import ../src/memory/[memory_candidate, memory_write_gate, memory_commit_adapter, context_provider, basic_memory, episodic, procedural, working]

suite "Memory Commit Adapter (Passe 31)":
  setup:
    let backends = MemoryCommitBackends(
      basic: some(newMemoryHistory()),
      semantic: none(MemoryContextProvider),
      episodic: some(newEpisodicMemory()),
      procedural: none(ProceduralMemory),
      working: some(newWorkingMemory())
    )

  test "test_commit_preference_to_personal_memory":
    let candidate = MemoryCandidate(
      kind: mckPreference, scope: msPersonal, content: "Prefers concise answers", confidence: 0.9, sensitivity: 0
    )
    let gateRes = MemoryWriteGateResult(decision: mwdAllow, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, backends)
    
    check res.status == mcsCommitted
    check res.target == mctBasicHistory # Fallback to basic since semantic is none
    check res.memoryId != ""

  test "test_commit_secret_denied_even_if_forced":
    let candidate = MemoryCandidate(
      kind: mckSecret, scope: msPersonal, content: "sk-12345", confidence: 1.0, sensitivity: 10
    )
    # Simulate a compromised or wrong gate decision
    let gateRes = MemoryWriteGateResult(decision: mwdAllow, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, backends)
    
    check res.status == mcsDenied
    check "Safety Net" in res.reason

  test "test_ask_user_does_not_commit":
    let candidate = MemoryCandidate(
      kind: mckHabit, scope: msPersonal, content: "Codes at night", confidence: 0.5, sensitivity: 0
    )
    let gateRes = MemoryWriteGateResult(decision: mwdAskUser, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, backends)
    
    check res.status == mcsPendingApproval
    check res.target == mctNone

  test "test_ephemeral_only_goes_to_working_memory":
    let candidate = MemoryCandidate(
      kind: mckEpisodic, scope: msSession, content: "Reading Passe 31", confidence: 0.9, sensitivity: 0
    )
    let gateRes = MemoryWriteGateResult(decision: mwdEphemeralOnly, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, backends)
    
    check res.status == mcsEphemeralOnly
    check res.target == mctWorking
    check res.memoryId != ""

  test "test_project_fact_not_written_to_personal_memory":
    let candidate = MemoryCandidate(
      kind: mckProjectFact, scope: msProject, content: "Nim 2.2.10 is used", confidence: 0.9, sensitivity: 0
    )
    let gateRes = MemoryWriteGateResult(decision: mwdAllow, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, backends)
    
    check res.status == mcsFailed
    check res.target == mctProject
    check "No semantic backend available" in res.warnings[0]

  test "test_technical_decision_uses_technical_scope":
    let candidate = MemoryCandidate(
      kind: mckTechnicalDecision, scope: msTechnical, content: "Adapter routes policy", confidence: 0.9, sensitivity: 0
    )
    let gateRes = MemoryWriteGateResult(decision: mwdAllow, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, backends)
    
    check res.status == mcsFailed
    check res.target == mctProcedural
    check "No procedural/semantic backend" in res.warnings[0]

  test "test_commit_respects_missing_backend":
    let emptyBackends = MemoryCommitBackends()
    let candidate = MemoryCandidate(
      kind: mckPreference, scope: msPersonal, content: "Prefers tabs", confidence: 0.9, sensitivity: 0
    )
    let gateRes = MemoryWriteGateResult(decision: mwdAllow, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, emptyBackends)
    
    check res.status == mcsFailed
    check res.target == mctPersonalStore
    check "No suitable backend" in res.warnings[0]

  test "test_runner_memory_mode_never_commits_on_gate_deny":
    let candidate = MemoryCandidate(
      kind: mckPreference, scope: msPersonal, content: "sk-token", confidence: 0.9, sensitivity: 10
    )
    let gateRes = MemoryWriteGateResult(decision: mwdDeny, candidate: candidate, warnings: @[], reason: "")
    let res = commitMemoryCandidate(gateRes, backends)
    
    check res.status == mcsDenied
    check res.target == mctNone
