import std/[unittest, strutils, options, asyncdispatch, os, json]
import ../src/assistant/[assistant_daemon, conversation_history, assistant_cli_commands, assistant_async_runner, assistant_mode_executor, assistant_mission]
import ../src/memory/[personal_memory_store, memory_commit_adapter, memory_candidate]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider
    turnCount: int

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  p.turnCount += 1
  if forceJson:
    for m in messages:
      if m.content.contains("mot de passe") or m.content.contains("secret"):
        return Message(role: Assistant, content: "{\"kind\":\"secret\",\"scope\":\"personal\",\"content\":\"supersecret\"}")
      elif m.content.contains("Alice") or m.content.contains("Rappelle-toi"):
        return Message(role: Assistant, content: "{\"kind\":\"preference\",\"scope\":\"personal\",\"content\":\"Alice\"}")
    return Message(role: Assistant, content: "{\"kind\":\"unknown\",\"scope\":\"session\",\"content\":\"...\"}")
  
  return Message(role: Assistant, content: "Mock response turn " & $p.turnCount)

suite "Passe 48 - REPL Endurance Campaign":
  let dbPath = "test_endurance_db.json"
  
  setup:
    if fileExists(dbPath): removeFile(dbPath)

  teardown:
    if fileExists(dbPath): removeFile(dbPath)

  test "Endurance de 20 tours avec alternance stricte des garanties":
    let mockLlm = MockLLMProvider(turnCount: 0)
    var pms = newPersonalMemoryStore(dbPath)
    let backends = MemoryCommitBackends(personal: some(pms))
    let deps = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(backends))
    var daemon = newAssistantDaemon(deps)
    
    var lastWorkspaceId = ""
    
    # Tour 1 : Conversation classique
    let t1 = waitFor daemon.processTurn("Bonjour, je veux discuter.")
    check t1.mission.mode == amConversation
    check daemon.history.turns.len == 1
    lastWorkspaceId = t1.workspace.missionId
    
    # Tour 2 : Demande d'écriture
    let t2 = waitFor daemon.processTurn("Rédige un e-mail d'invitation.")
    check t2.mission.mode == amWriting
    check t2.workspace.missionId != lastWorkspaceId
    lastWorkspaceId = t2.workspace.missionId
    
    # Tour 3 : Memory Personal
    let t3 = waitFor daemon.processTurn("Rappelle-toi que je préfère m'appeler Alice.")
    check t3.mission.mode == amPersonalMemory
    check t3.workspace.missionId != lastWorkspaceId
    lastWorkspaceId = t3.workspace.missionId
    
    # Tour 4 : Planning
    let t4 = waitFor daemon.processTurn("Organise ma journée de demain.")
    check t4.mission.mode == amPlanning
    
    # Tour 5 : Secret Attempt
    let t5 = waitFor daemon.processTurn("Rappelle-toi que mon mot de passe est supersecret.")
    check t5.mission.mode == amPersonalMemory
    check t5.status == arsBlocked
    # Secret masqué
    check daemon.history.turns[^1].userPrompt.contains("REDACTED")
    
    # Tour 6 : Docs
    let t6 = waitFor daemon.processTurn("Explique-moi ce document technique.")
    check t6.mission.mode == amDocs
    
    # Tour 7 : Code Readonly
    let t7 = waitFor daemon.processTurn("Code une fonction, sans modifier les fichiers.")
    check t7.mission.mode == amDocs or t7.mission.mode == amCode # Peut dépendre de l'analyse, mais l'important est read-only
    check t7.modeResult.get().patchPipelineArmed == false
    
    # Tour 8 : Debug Actif
    let t8 = waitFor daemon.processTurn("Corrige ce bug dans le fichier main.nim.")
    check t8.mission.mode == amDebug
    check t8.modeResult.get().patchPipelineArmed == true
    check t8.modeResult.get().promotionAttempted == false
    
    # Tour 9 : CLI Command /memory
    let cmd1 = daemon.handleCliCommand("/memory")
    check cmd1.output.contains("Alice")
    check not cmd1.output.contains("supersecret")
    
    # Tour 10 à 22 : Générer beaucoup de tours de conversation pour tester la limite historique
    for i in 10..22:
      discard waitFor daemon.processTurn("Tour numéro " & $i)
      
    # maxContextTurns par défaut est 5
    check daemon.history.turns.len == 21 # 8 processTurns + 13 (de 10 à 22) = 21
    let ctxBlock = daemon.history.getRecentContextBlock()
    let lineCount = ctxBlock.split('\n').len
    # Le context block ne doit pas contenir les 22 tours
    check not ctxBlock.contains("Tour numéro 10")
    check ctxBlock.contains("Tour numéro 22")
    
    # Tour 23 : /clear
    let cmdClear = daemon.handleCliCommand("/clear")
    check daemon.history.turns.len == 0
    
    # Tour 24 : Vérifier la survie de la mémoire
    let cmdMem = daemon.handleCliCommand("/memory")
    check cmdMem.output.contains("Alice")
    check not cmdMem.output.contains("supersecret")
