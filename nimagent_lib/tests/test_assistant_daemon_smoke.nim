import std/[unittest, asyncdispatch, options, strutils, json, tables]
import ../src/assistant/[assistant_daemon, assistant_async_runner, assistant_mode_executor, mission_workspace, assistant_mission]
import ../src/memory/[personal_memory_store, memory_commit_adapter, memory_candidate, memory_write_gate]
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
  return Message(role: Assistant, content: "Mock response")

suite "Passe 44 - Assistant Daemon Smoke Tests":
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

  test "Daemon mémorise une préférence au tour 1 et la récupère au tour 2":
    let t1 = waitFor daemon.processTurn("Rappelle-toi que je préfère m'appeler Alice.")
    check t1.mission.mode == amPersonalMemory
    check t1.memoryCommit.isSome
    check t1.memoryCommit.get().status == mcsCommitted
    check daemon.turnCount == 1
    
    # Check that memory was committed
    let records = pms.searchPersonalMemory("Alice")
    check records.len > 0
    check records[0].content.contains("Alice")
    
    # Tour 2
    let t2 = waitFor daemon.processTurn("Alice")
    check t2.mission.mode == amConversation
    let sources = t2.workspace.getWorkspaceItemsByKind(wikSource)
    check sources.len == 1
    check sources[0].content.contains("Alice")
    check t2.workspace.missionId != t1.workspace.missionId
    check daemon.turnCount == 2

  test "Daemon refuse un secret":
    let t = waitFor daemon.processTurn("Rappelle-toi que mon mot de passe est azerty.")
    check t.mission.mode == amPersonalMemory
    check t.memoryCommit.isNone # Blocked by gate
    let decs = t.workspace.getWorkspaceItemsByKind(wikDecision)
    check decs.len == 1
    check decs[0].content == "mwdDeny"
    check t.status == arsBlocked
