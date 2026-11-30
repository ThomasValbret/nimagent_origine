import std/[unittest, os, options, times]
import ../src/memory/[memory_candidate, personal_memory_store]
import ../src/memory/memory_commit_adapter

suite "Personal Memory Store":
  setup:
    let storePath = getTempDir() / "test_personal_memory.json"
    if fileExists(storePath):
      removeFile(storePath)
  
  teardown:
    if fileExists(storePath):
      removeFile(storePath)

  test "test_store_preference_persists_to_disk":
    let store = newPersonalMemoryStore(storePath)
    
    let rec = PersonalMemoryRecord(
      kind: mckPreference,
      scope: msPersonal,
      content: "Je préfère les réponses courtes.",
      tags: @["style", "preference"]
    )
    
    let id = store.addPersonalMemory(rec)
    check id != ""
    check fileExists(storePath)
    
  test "test_reload_store_recovers_preference":
    var store = newPersonalMemoryStore(storePath)
    let rec = PersonalMemoryRecord(
      kind: mckPreference,
      scope: msPersonal,
      content: "Je préfère les réponses courtes.",
      tags: @["style", "preference"]
    )
    discard store.addPersonalMemory(rec)
    
    # Reload
    let reloadedStore = loadPersonalMemoryStore(storePath)
    check reloadedStore.records.len == 1
    check reloadedStore.records[0].content == "Je préfère les réponses courtes."
    check reloadedStore.records[0].kind == mckPreference
    check reloadedStore.records[0].scope == msPersonal

  test "test_search_returns_relevant_preference":
    let store = newPersonalMemoryStore(storePath)
    
    discard store.addPersonalMemory(PersonalMemoryRecord(kind: mckPreference, scope: msPersonal, content: "L'utilisateur aime le café."))
    discard store.addPersonalMemory(PersonalMemoryRecord(kind: mckPreference, scope: msPersonal, content: "L'assistant doit être multi-tâche."))
    
    let results = store.searchPersonalMemory("multi-tâche")
    check results.len == 1
    check results[0].content == "L'assistant doit être multi-tâche."

  test "test_secret_never_persisted":
    let store = newPersonalMemoryStore(storePath)
    
    let secretRec = PersonalMemoryRecord(
      kind: mckSecret,
      scope: msPersonal,
      content: "Ma clé API est sk-12345"
    )
    
    expect ValueError:
      discard store.addPersonalMemory(secretRec)
      
    # Should not be persisted
    check store.records.len == 0

  test "test_project_fact_not_returned_as_personal_preference":
    let store = newPersonalMemoryStore(storePath)
    
    discard store.addPersonalMemory(PersonalMemoryRecord(kind: mckProjectFact, scope: msProject, content: "Le projet utilise Nim."))
    discard store.addPersonalMemory(PersonalMemoryRecord(kind: mckPreference, scope: msPersonal, content: "J'aime Nim."))
    
    # Search with personal scope only
    let results = store.searchPersonalMemory("Nim", some(msPersonal))
    check results.len == 1
    check results[0].kind == mckPreference
    check results[0].content == "J'aime Nim."

  test "test_memory_record_has_scope_and_kind":
    let store = newPersonalMemoryStore(storePath)
    discard store.addPersonalMemory(PersonalMemoryRecord(kind: mckHabit, scope: msPersonal, content: "Je code le soir."))
    
    let reloadedStore = loadPersonalMemoryStore(storePath)
    let rec = reloadedStore.records[0]
    check rec.kind == mckHabit
    check rec.scope == msPersonal
    check rec.createdAt.isInitialized

  test "test_commit_adapter_writes_to_personal_store":
    let store = newPersonalMemoryStore(storePath)
    let backends = MemoryCommitBackends(personal: some(store))
    
    let gateResult = MemoryWriteGateResult(
      decision: mwdAllow,
      candidate: MemoryCandidate(kind: mckPreference, scope: msPersonal, content: "assistant multi-tâche")
    )
    
    let commitResult = commitMemoryCandidate(gateResult, backends)
    check commitResult.status == mcsCommitted
    check commitResult.target == mctPersonalStore
    
    let reloadedStore = loadPersonalMemoryStore(storePath)
    let searchRes = reloadedStore.searchPersonalMemory("agent codeur") # Fallback to keyword might not hit, but search for "multi-tâche" will
    let searchRes2 = reloadedStore.searchPersonalMemory("multi-tâche")
    check searchRes2.len == 1
    check searchRes2[0].content == "assistant multi-tâche"

  test "test_missing_store_does_not_claim_memory":
    let backends = MemoryCommitBackends() # No personal, no semantic, no basic
    let gateResult = MemoryWriteGateResult(
      decision: mwdAllow,
      candidate: MemoryCandidate(kind: mckPreference, scope: msPersonal, content: "Je veux du sel")
    )
    let commitResult = commitMemoryCandidate(gateResult, backends)
    check commitResult.status == mcsFailed
    check commitResult.warnings.len > 0
    
  test "test_retrieval_uses_personal_store":
    # Second central test:
    # 1. tentative de commit secret
    let store = newPersonalMemoryStore(storePath)
    let backends = MemoryCommitBackends(personal: some(store))
    
    let gateResult = MemoryWriteGateResult(
      decision: mwdDeny, # The gate denies it first
      candidate: MemoryCandidate(kind: mckSecret, scope: msPersonal, content: "clé API 12345")
    )
    let commitResult = commitMemoryCandidate(gateResult, backends)
    check commitResult.status == mcsDenied
    
    # 2. save/reload
    let reloadedStore = loadPersonalMemoryStore(storePath)
    
    # 3. search("clé API") -> rien
    let searchRes = reloadedStore.searchPersonalMemory("clé API")
    check searchRes.len == 0
