import std/[unittest, strutils, options, asyncdispatch, os, json]
import ../src/assistant/[assistant_daemon, conversation_history, assistant_cli_commands, assistant_async_runner, assistant_mode_executor, assistant_mission]
import ../src/memory/[personal_memory_store, memory_commit_adapter]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if forceJson:
    for m in messages:
      if m.content.contains("mot de passe"):
        return Message(role: Assistant, content: "{\"kind\":\"secret\",\"scope\":\"personal\",\"content\":\"azerty1234\"}")
    return Message(role: Assistant, content: "{\"kind\":\"preference\",\"scope\":\"personal\",\"content\":\"Alice\"}")
  return Message(role: Assistant, content: "Mock response")

suite "Passe 47 - REPL Acceptance & Restart Recovery":
  let dbPath = "test_daemon_recovery_db.json"
  
  setup:
    if fileExists(dbPath): removeFile(dbPath)

  teardown:
    if fileExists(dbPath): removeFile(dbPath)

  test "Le démon conserve la mémoire personnelle entre deux redémarrages (Restart Recovery)":
    let mockLlm = MockLLMProvider()
    
    # Instance 1: Création et mémorisation
    var pms1 = newPersonalMemoryStore(dbPath)
    let backends1 = MemoryCommitBackends(personal: some(pms1))
    let deps1 = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(backends1))
    var daemon1 = newAssistantDaemon(deps1)
    
    # On ajoute une préférence
    discard waitFor daemon1.processTurn("Rappelle-toi que je préfère m'appeler Alice.")
    
    # On vérifie que la préférence est dans PMS 1
    let records1 = pms1.searchPersonalMemory("Alice")
    check records1.len > 0
    
    # On simule un redémarrage (nouvelle instance du daemon, qui reload le DB)
    var pms2 = loadPersonalMemoryStore(dbPath)
    
    let backends2 = MemoryCommitBackends(personal: some(pms2))
    let deps2 = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(backends2))
    var daemon2 = newAssistantDaemon(deps2)
    
    let records2 = pms2.searchPersonalMemory("Alice")
    check records2.len > 0
    check records2[0].content.contains("Alice")
    
    # Et le nouveau démon peut récupérer cette info
    let resMemory = daemon2.handleCliCommand("/memory")
    check resMemory.output.contains("Alice")

  test "Les secrets refusés ne réapparaissent jamais après redémarrage":
    let mockLlm = MockLLMProvider()
    var pms1 = newPersonalMemoryStore(dbPath)
    let deps1 = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(MemoryCommitBackends(personal: some(pms1))))
    var daemon1 = newAssistantDaemon(deps1)
    
    discard waitFor daemon1.processTurn("Rappelle-toi que mon mot de passe est azerty1234")
    # L'historique en mémoire vive doit contenir [REDACTED]
    check daemon1.history.turns[^1].userPrompt.contains("REDACTED")
    
    # Redémarrage
    var pms2 = loadPersonalMemoryStore(dbPath)
    let deps2 = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(MemoryCommitBackends(personal: some(pms2))))
    var daemon2 = newAssistantDaemon(deps2)
    
    let resMemory = daemon2.handleCliCommand("/memory")
    check not resMemory.output.contains("azerty")
    check not resMemory.output.contains("REDACTED") # L'historique n'a pas été sauvegardé !

  test "/clear n'efface que l'historique et laisse la mémoire intacte":
    let mockLlm = MockLLMProvider()
    var pms1 = newPersonalMemoryStore(dbPath)
    let deps1 = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(MemoryCommitBackends(personal: some(pms1))))
    var daemon1 = newAssistantDaemon(deps1)
    
    discard waitFor daemon1.processTurn("Rappelle-toi que je préfère m'appeler Alice.")
    
    check daemon1.history.turns.len == 1
    
    let clearRes = daemon1.handleCliCommand("/clear")
    check daemon1.history.turns.len == 0
    
    let memoryRes = daemon1.handleCliCommand("/memory")
    check memoryRes.output.contains("Alice")

  test "Promotion de patch reste impossible par défaut (ReadOnly ou amDebug stricte)":
    let mockLlm = MockLLMProvider()
    var pms1 = newPersonalMemoryStore(dbPath)
    let deps1 = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(MemoryCommitBackends(personal: some(pms1))))
    var daemon1 = newAssistantDaemon(deps1)
    
    let t = waitFor daemon1.processTurn("Corrige cette erreur.")
    # On est potentiellement en amDebug
    check t.mission.mode == amDebug
    # Sans confirmation utilisateur (ou sans actionGate paramétrée pour auto-promote), ça ne doit jamais promouvoir
    check t.modeResult.isSome
    check t.modeResult.get().promotionAttempted == false
