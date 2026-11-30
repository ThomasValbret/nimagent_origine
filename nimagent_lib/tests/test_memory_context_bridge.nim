import std/[unittest, json, options, strutils, asyncdispatch, tables, hashes]
import ../src/agent
import ../src/providers/base
import ../src/contextual_safety_runtime/core/context_types
import ../src/memory/semantic
import ../src/contextual_safety_runtime/runtime/[contextual_runtime_hooks, minimal_orchestrator, memory_context_bridge]
import ../src/contextual_safety_runtime/reflection/[action_gate, action_types, reflection_types]
import ../src/contextual_safety_runtime/patch/patch_types
import ../src/contextual_safety_runtime/patch/patch_validator
import ../src/tools/registry
import ../src/contextual_safety_runtime/context/context_window
import ../src/contextual_safety_runtime/router/intent_router

type
  MockProvider = ref object of LLMProvider

method generate*(provider: MockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mock response")

suite "Memory Context Bridge (Passe 21)":
  setup:
    let provider = MockProvider()
    var agent = newAgent("TestAgent", provider)
    
    let policy = ContextPolicy(
      maxInputTokens: 8000,
      allowGitRead: false,
      allowExec: false
    )
    var state = ContextualRuntimeState(
      originalPrompt: "Search memory",
      policy: policy
    )
    
    var prep = prepareContextForTask("Search memory", "/home/quentin/Work/nim/nimagent_lib/tests", policy)
    state.prepared = some(prep)
    
    var memory = newSemanticMemory()
    # Adding a concept with id "query" and category "query" so that its HRR vector matches the hardcoded encoding in retrieveBySimilarity
    memory.addConcept("query", "Math Bug", "The add function has a minus instead of plus", "query")
    
    installMemorySearchTool(agent, state, memory)
    let tool = agent.tools.tools["ctx_memory_search"]

  test "Tool is registered correctly":
    check tool.name == "ctx_memory_search"
    check tool.schema{"required"}.elems.len == 1
    
  test "Search returns hypothesis view":
    let args = %*{"query": "Math Bug"}
    let res = waitFor tool.action(args)
    check res.status == tsSuccess
    check "Hypothetical/Non-Canonical" in res.data
    check "Math Bug" in res.data
    
    # Check that a view was added to the context window
    let p = state.prepared.get()
    check p.cw.activeViews.len > 0
    var foundView: ContextView
    for k, mv in p.cw.activeViews:
      if mv.view.kind == cvHypothesis:
        foundView = mv.view
    let view = foundView
    
    check view.kind == cvHypothesis
    check view.lossiness == lsSpeculative
    check view.isStale == false
    check view.metadata.hasKey("nonCanonical")
    check view.metadata.hasKey("memoryHint")
    check view.provenance.sources.len == 0

  test "ActionGate remains agNeedRaw without cvRaw":
    let args = %*{"query": "Math Bug"}
    discard waitFor tool.action(args)
    let p = state.prepared.get()
    
    let actionReq = ActionRequest(
      kind: akProposePatch,
      targetPath: "math.nim",
      reason: "Fix bug"
    )
    let profile = TaskProfile(primaryKind: tkCode)
    
    let gateRes = evaluateAction(actionReq, profile, p.cw, Reflection(), policy)
    
    # Needs raw view!
    check gateRes.decision == agNeedRaw
    check "Cannot propose patch without specific raw view" in gateRes.message

  test "Memory + cvDiff + skeleton without cvRaw -> agNeedRaw":
    let args = %*{"query": "Math Bug"}
    discard waitFor tool.action(args)
    var p = state.prepared.get()
    
    # Simulate a cvDiff view
    var diffView = ContextView(
      id: "diff_1",
      kind: cvDiff,
      lossiness: lsExtractive,
      isStale: false,
      provenance: Provenance(sources: @[SourceRef(path: "math.nim")]),
      locator: some(ViewLocator(kind: vlReadDiff, toolName: "ctx_read_diff", args: initTable[string, string](), reason: ""))
    )
    discard p.cw.addView(diffView)
    
    # Simulate a cvSkeleton view
    var skeletonView = ContextView(
      id: "skel_1",
      kind: cvSkeleton,
      lossiness: lsStructural,
      isStale: false,
      provenance: Provenance(sources: @[SourceRef(path: "math.nim")]),
      locator: some(ViewLocator(kind: vlReadRange, toolName: "ctx_read_skeleton", args: initTable[string, string](), reason: ""))
    )
    discard p.cw.addView(skeletonView)
    
    let actionReq = ActionRequest(
      kind: akProposePatch,
      targetPath: "math.nim",
      reason: "Fix bug"
    )
    let profile = TaskProfile(primaryKind: tkCode)
    
    let gateRes = evaluateAction(actionReq, profile, p.cw, Reflection(), policy)
    
    # cvDiff does not satisfy agNeedRaw
    check gateRes.decision == agNeedRaw
    check "requires a raw view" in gateRes.message

  test "PatchValidator refuses memory-only evidence":
    let args = %*{"query": "Math Bug"}
    discard waitFor tool.action(args)
    let p = state.prepared.get()
    var viewId = ""
    for k, mv in p.cw.activeViews:
      if mv.view.kind == cvHypothesis:
        viewId = k
    let view = p.cw.activeViews[viewId].view
    
    let proposal = PatchProposal(
      targetPaths: @["math.nim"],
      hunks: @[
        PatchHunk(
          targetPath: "math.nim",
          oldStart: 1,
          oldEnd: 1,
          oldContent: "return a - b",
          newContent: "return a + b",
          reason: "Fix from memory",
          evidenceViewIds: @[viewId]
        )
      ],
      rationale: "Fix from memory",
      evidenceViewIds: @[viewId],
      expectedTests: @["test.nim"]
    )
    
    let valRes = validatePatchProposal(proposal, TaskProfile(primaryKind: tkCode), p.cw, Reflection(), policy)
    check valRes.status == ppsNeedsRaw
    
    var hasValidError = false
    for check in valRes.checks:
      if not check.passed and "lacks covering raw view" in check.message:
        hasValidError = true
        
    check hasValidError
