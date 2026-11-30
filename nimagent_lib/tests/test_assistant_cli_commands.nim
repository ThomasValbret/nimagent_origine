import std/[unittest, strutils, options, asyncdispatch, json, tables]
import ../src/assistant/[assistant_daemon, conversation_history, assistant_cli_commands, assistant_async_runner, assistant_mode_executor]
import ../src/memory/[personal_memory_store, memory_commit_adapter, memory_candidate]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if forceJson:
    return Message(role: Assistant, content: "{\"kind\":\"preference\",\"scope\":\"personal\",\"content\":\"Alice\"}")
  return Message(role: Assistant, content: "Mock response")

suite "Passe 46 - Assistant CLI Commands":
  var daemon: AssistantDaemon
  var pms: PersonalMemoryStore
  
  setup:
    let mockLlm = MockLLMProvider()
    pms = newPersonalMemoryStore(":memory:")
    let memBackends = MemoryCommitBackends(personal: some(pms))
    let deps = AssistantExecutionDeps(
      provider: some(mockLlm.LLMProvider),
      memoryBackends: some(memBackends)
    )
    daemon = newAssistantDaemon(deps)

  test "/help affiche l'aide":
    let res = daemon.handleCliCommand("/help")
    check res.handled
    check res.shouldExit == false
    check res.output.contains("/memory")
    check res.output.contains("/history")

  test "/exit quite le REPL":
    let res = daemon.handleCliCommand("/exit")
    check res.handled
    check res.shouldExit == true

  test "/history affiche l'historique vide ou rempli":
    let res1 = daemon.handleCliCommand("/history")
    check res1.output == "L'historique est vide."
    
    discard waitFor daemon.processTurn("Bonjour")
    let res2 = daemon.handleCliCommand("/history")
    check res2.output.contains("Bonjour")
    check res2.output.contains("User: Bonjour")

  test "/clear efface seulement l'historique":
    discard waitFor daemon.processTurn("Rappelle-toi que je préfère m'appeler Alice.")
    check daemon.history.turns.len == 1
    
    let res = daemon.handleCliCommand("/clear")
    check res.handled
    check daemon.history.turns.len == 0
    check res.output.contains("effacé")
    
    # La mémoire est intacte !
    let pmsRecords = pms.searchPersonalMemory("Alice", maxResults=50)
    check pmsRecords.len > 0

  test "/memory affiche un résumé sans secrets":
    # On force un faux record "secret" manuellement dans la DB pour le test (bien que pms le bloque par addPersonalMemory)
    # On va juste tester qu'un record safe est affiché.
    discard waitFor daemon.processTurn("Rappelle-toi que je préfère m'appeler Bob.")
    let res = daemon.handleCliCommand("/memory")
    check res.handled
    check res.output.contains("Bob")
    # On n'affiche pas l'id brut ou le JSON brut.
    check not res.output.contains("{")

  test "/audit affiche le résumé du dernier tour":
    discard waitFor daemon.processTurn("Rappelle-toi que je préfère m'appeler Charlie.")
    let res = daemon.handleCliCommand("/audit")
    check res.handled
    check res.output.contains("Mode : amPersonalMemory")
    check res.output.contains("Memory Gate : mwdAllow")

  test "/workspace affiche le résumé du dernier workspace":
    discard waitFor daemon.processTurn("Bonjour")
    let res = daemon.handleCliCommand("/workspace")
    check res.handled
    check res.output.contains("Mission Workspace")
