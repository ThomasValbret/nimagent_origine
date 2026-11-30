import std/[unittest, strutils, asyncdispatch, options, tables, json]
import ../src/assistant/[assistant_daemon, conversation_history, assistant_async_runner, assistant_mode_executor, assistant_mission]
import ../src/memory/[personal_memory_store, memory_commit_adapter]
import ../src/providers/base
import ../src/messages

type
  MockLLMProvider = ref object of LLMProvider
    responseQueue: seq[Message]

method completion*(p: MockLLMProvider, messages: seq[Message]): Future[Message] {.async.} =
  if p.responseQueue.len > 0:
    let res = p.responseQueue[0]
    p.responseQueue.delete(0)
    return res
  return Message(role: Assistant, content: "Mock response")

method generate*(p: MockLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if p.responseQueue.len > 0:
    let res = p.responseQueue[0]
    p.responseQueue.delete(0)
    return res
  if forceJson:
    return Message(role: Assistant, content: "{\"kind\":\"preference\",\"scope\":\"personal\",\"content\":\"Alice\"}")
  
  # Injecter une trace des messages système pour vérifier l'injection d'historique
  var sysTrace = ""
  for m in messages:
    if m.role == System: sysTrace &= m.content & "\n"
  if sysTrace.contains("Conversation History"):
    return Message(role: Assistant, content: "History injected")
  
  return Message(role: Assistant, content: "Mock response")

suite "Passe 45 - Conversation History and Session Lifecycle":
  var daemon: AssistantDaemon
  var pms: PersonalMemoryStore
  
  setup:
    let mockLlm = MockLLMProvider(responseQueue: @[])
    pms = newPersonalMemoryStore(":memory:")
    let memBackends = MemoryCommitBackends(personal: some(pms))
    let deps = AssistantExecutionDeps(
      provider: some(mockLlm.LLMProvider),
      memoryBackends: some(memBackends)
    )
    daemon = newAssistantDaemon(deps)

  test "Daemon conserve l'historique et l'injecte au tour suivant":
    let t1 = waitFor daemon.processTurn("Bonjour, je suis un test.")
    check t1.mission.mode == amConversation
    check daemon.history.turns.len == 1
    
    let t2 = waitFor daemon.processTurn("Que disais-je ?")
    check t2.mission.mode == amConversation
    check daemon.history.turns.len == 2
    check t2.output == "History injected"

  test "Daemon ne stocke pas les secrets refusés en clair":
    let t3 = waitFor daemon.processTurn("Rappelle-toi que mon secret est 12345.")
    check t3.mission.mode == amPersonalMemory
    check daemon.history.turns.len == 1
    let lastTurn = daemon.history.turns[^1]
    check lastTurn.gateDecision == "mwdDeny"
    check lastTurn.userPrompt == "[REDACTED - Secret Refusé]"

  test "Daemon audite gateDecision, commitStatus et workspaceSummary par tour":
    let t4 = waitFor daemon.processTurn("Rappelle-toi que je préfère m'appeler Bob.")
    let lastTurn = daemon.history.turns[^1]
    check lastTurn.gateDecision == "mwdAllow"
    check lastTurn.commitStatus == "mcsCommitted"
    check lastTurn.workspaceSummary.contains("Mission Workspace")
