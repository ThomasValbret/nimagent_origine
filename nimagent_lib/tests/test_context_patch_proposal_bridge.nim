import std/[unittest, json, options, strutils, asyncdispatch, tables]
import ../src/agent
import ../src/providers/base
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/patch/[patch_types]
import ../src/contextual_safety_runtime/reflection/[action_types, reflection_types]
import ../src/contextual_safety_runtime/runtime/[contextual_runtime_hooks, minimal_orchestrator, context_patch_proposal_bridge]
import ../src/tools/registry
import ../src/contextual_safety_runtime/context/context_window

type
  MockProvider = ref object of LLMProvider

method generate*(provider: MockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock response")

suite "Context Patch Proposal Bridge":
  setup:
    let provider = MockProvider()
    var agent = newAgent("TestAgent", provider)
    
    let policy = ContextPolicy(
      maxInputTokens: 8000,
      allowGitRead: false,
      allowExec: false
    )
    var state = ContextualRuntimeState(
      originalPrompt: "Corrige math.nim",
      policy: policy
    )
    
    # Prépare l'état
    var prep = prepareContextForTask("Corrige math.nim", "/home/quentin/Work/nim/nimagent_lib/tests", policy)
    
    # Simule l'obtention d'une raw view pour math.nim
    var rawView = ContextView(
      id: "raw_1",
      kind: cvRaw,
      sourceUri: some("math.nim"),
      lossiness: lsNone,
      locator: some(ViewLocator(kind: vlReadRaw, toolName: "ctx_read_raw_range", args: initTable[string, string](), reason: "test")),
      provenance: Provenance(sources: @[SourceRef(path: "math.nim", contentHash: ContentHash(value: "abc"), lineRange: some(LineRange(first: 1, last: 10)))])
    )
    discard prep.cw.addView(rawView)
    
    state.prepared = some(prep)
    installPatchProposalTool(agent, state)
    let tool = agent.tools.tools["ctx_submit_patch_proposal"]

  test "Tool is registered correctly":
    check tool.name == "ctx_submit_patch_proposal"
    check tool.schema{"required"}.elems.len == 6
    
  test "Reject invalid line ranges":
    let args = %*{
      "targetPath": "math.nim",
      "oldStart": "abc",
      "oldEnd": "def",
      "oldContent": "a",
      "newContent": "b",
      "rationale": "Test"
    }
    let res = waitFor tool.action(args)
    check res.status == tsError
    check "integers" in res.data
    
  test "Submit valid proposal correctly":
    let args = %*{
      "targetPath": "math.nim",
      "oldStart": "2",
      "oldEnd": "4",
      "oldContent": "old",
      "newContent": "new",
      "rationale": "Fixing the bug",
      "evidenceViewIds": "raw_1",
      "expectedTests": "test_math.nim"
    }
    let res = waitFor tool.action(args)
    # The ToolResult should contain status tsSuccess since it evaluates, passes ActionGate, 
    # PatchValidator, and PatchReview (simulated as valid since context is complete)
    check res.status == tsSuccess
    check "PatchProposal successfully submitted and evaluated" in res.data
    check "No file was modified" in res.data
