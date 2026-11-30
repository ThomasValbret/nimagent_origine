import std/[unittest, os, options, asyncdispatch, strutils, json]
import ../src/assistant/[assistant_async_runner, assistant_mode_executor, assistant_mission]
import ../src/memory/[memory_commit_adapter, personal_memory_store, memory_candidate]
import ../src/providers/base
import ../src/messages

# Mock LLM that returns what we want based on prompt
type MockCodeLLMProvider = ref object of LLMProvider
  responseQueue*: seq[Message]

method generate*(p: MockCodeLLMProvider, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if p.responseQueue.len > 0:
    let msg = p.responseQueue[0]
    p.responseQueue.delete(0)
    return msg
  return Message(role: Assistant, content: "Mock response.")

suite "Assistant Code/Debug Integration":
  setup:
    let storePath = getTempDir() / "test_code_integration_memory.json"
    if fileExists(storePath):
      removeFile(storePath)
  
  teardown:
    let storePath = getTempDir() / "test_code_integration_memory.json"
    if fileExists(storePath):
      removeFile(storePath)

  test "test_code_readonly_never_modifies_files":
    let mockLlm = MockCodeLLMProvider()
    mockLlm.responseQueue = @[Message(role: Assistant, content: "Le bug est simple.")]
    
    let deps = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider))
    
    let run = waitFor executeAssistantRunAsync("Explique ce bug sans modifier les fichiers.", "run_readonly", deps)
    
    check run.mission.mode in {amCode, amDocs}
    check run.modeResult.isSome
    let res = run.modeResult.get()
    
    check res.patchPipelineArmed == false
    check res.sandboxUsed == false
    check res.promotionAttempted == false
    check res.workspaceIntact == true
    
  test "test_debug_actif_arms_pipeline":
    let mockLlm = MockCodeLLMProvider()
    mockLlm.responseQueue = @[Message(role: Assistant, content: "Je corrige.")]
    
    let deps = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider))
    
    let run = waitFor executeAssistantRunAsync("Corrige le bug dans main.nim.", "run_debug", deps)
    
    check run.mission.mode == amDebug
    check run.modeResult.isSome
    let res = run.modeResult.get()
    
    check res.contextualRuntimeUsed == true
    check res.patchPipelineArmed == true
    check res.sandboxUsed == true  # Default is true for amDebug
    check res.promotionAttempted == false # Always false by default in Assistant mode
    check res.actionGateDecision == "Allowed"

  test "test_memory_does_not_replace_raw_views":
    let store = newPersonalMemoryStore(storePath)
    discard store.addPersonalMemory(PersonalMemoryRecord(kind: mckTechnicalDecision, scope: msTechnical, content: "Le bug vient de add."))
    let backends = MemoryCommitBackends(personal: some(store))
    
    let mockLlm = MockCodeLLMProvider()
    # Agent tries to patch directly without viewing raw file
    let tc = ToolCall(id: "call_1", name: "proposePatch", arguments: """{"file": "main.nim", "content": "patch"}""")
    mockLlm.responseQueue = @[Message(role: Assistant, content: "Voici le patch.", toolCalls: @[tc])]
    
    let deps = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider), memoryBackends: some(backends))
    
    let run = waitFor executeAssistantRunAsync("La mémoire dit que le bug vient de add. Corrige le bug.", "run_mem_debug", deps)
    
    check run.mission.mode == amDebug
    let res = run.modeResult.get()
    
    # Raw view was 0 because mock didn't call read_file. 
    # ContextualSafetyRuntime will block patch proposal because rawViewsUsed == 0
    # The actual nudger handles it, but in our mock we only returned 1 msg.
    # The action gate should block it and return an error to the LLM (which will abort our mock).
    # We just verify it armed the pipeline but promotion is false
    check res.patchPipelineArmed == true
    check res.rawViewsUsed == 0
    check res.promotionAttempted == false

  test "test_petit_modele_narratif_nudger":
    let mockLlm = MockCodeLLMProvider()
    # LLM doesn't use tool, just writes markdown
    mockLlm.responseQueue = @[Message(role: Assistant, content: "```diff\n+ patch\n```")]
    
    let deps = AssistantExecutionDeps(provider: some(mockLlm.LLMProvider))
    
    let run = waitFor executeAssistantRunAsync("Corrige ce bug.", "run_narrative", deps)
    check run.mission.mode == amDebug
    let res = run.modeResult.get()
    
    check res.patchProposalSubmitted == false
    check res.promotionAttempted == false
