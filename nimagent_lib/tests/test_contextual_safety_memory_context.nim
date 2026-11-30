import std/[unittest, asyncdispatch, options, os, json]
import ../src/agent
import ../src/providers/base
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/contextual_safety_runtime
import ../src/memory/semantic
import ../src/memory/context_provider
import ../src/memory/semantic_context_provider
import ../src/contextual_safety_runtime/reflection/action_types

import ../src/messages

type MockProvider = ref object of LLMProvider

method generate*(p: MockProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "Mocked output")

suite "ContextualSafety Memory Context Bridge (Passe 23)":
  setup:
    let provider = MockProvider()
    var baseAgent = newAgent("TestAgent", provider)
    
    let root = getTempDir() / "nimagent_test_dh_mem"
    if not dirExists(root): createDir(root)
    
    let policy = ContextPolicy(
      maxInputTokens: 1000,
      allowGitRead: false,
      allowExec: true
    )
    
    let mission = ContextualSafetyMission(
      title: "Fix Bug with Memory",
      prompt: "Find bug and fix it using memory.",
      expectedOutputs: @["Bug fixed"],
      forbiddenActions: @[akApplyPatch]
    )
    
    var memory = newSemanticMemory()
    memory.addConcept("math_bug", "Math Bug", "add should do a + b", "code")
    let memProvider = newSemanticMemoryContextProvider(memory)

  test "test_contextual_safety_runtime_memory_hint_answer_mode":
    let config = ContextualSafetyConfig(
      mode: csmMemoryContextAnswer,
      root: root,
      policy: policy,
      allowSubAgents: false,
      allowPatchProposal: false,
      allowSandboxApply: false,
      allowPromotion: false,
      memory: some(MemoryContextProvider(memProvider)),
      simulateExecution: true
    )
    
    let res = waitFor runDeepContextualMission(mission, config, baseAgent)
    check res.audit.memoryNonCanonical == true
    check res.audit.memoryQueries.len > 0
    check res.audit.patchProposalIds.len == 0

  test "test_contextual_safety_runtime_memory_patch_proposal_requires_raw":
    let config = ContextualSafetyConfig(
      mode: csmMemoryPatchProposalDryRun,
      root: root,
      policy: policy,
      allowSubAgents: false,
      allowPatchProposal: true,
      allowSandboxApply: false,
      allowPromotion: false,
      memory: some(MemoryContextProvider(memProvider)),
      simulateExecution: true
    )
    
    let res = waitFor runDeepContextualMission(mission, config, baseAgent)
    check res.audit.memoryNonCanonical == true
    check res.audit.patchProposalIds.len > 0
    check res.audit.rawViewsUsed > 0
    check res.audit.sandboxUsed == false

  test "test_contextual_safety_runtime_memory_sandbox_dry_run_no_promotion":
    let config = ContextualSafetyConfig(
      mode: csmMemorySandboxDryRun,
      root: root,
      policy: policy,
      allowSubAgents: false,
      allowPatchProposal: true,
      allowSandboxApply: true,
      allowPromotion: false, # Force false
      memory: some(MemoryContextProvider(memProvider)),
      simulateExecution: true
    )
    
    let res = waitFor runDeepContextualMission(mission, config, baseAgent)
    check res.audit.memoryNonCanonical == true
    check res.audit.patchProposalIds.len > 0
    check res.audit.rawViewsUsed > 0
    check res.audit.sandboxUsed == true
    check res.audit.testsRun > 0
    check res.audit.promotionAttempted == false

  test "test_contextual_safety_runtime_audit_records_memory_results":
    let config = ContextualSafetyConfig(
      mode: csmMemoryContextAnswer,
      root: root,
      policy: policy,
      memory: some(MemoryContextProvider(memProvider)),
      simulateExecution: true
    )
    let res = waitFor runDeepContextualMission(mission, config, baseAgent)
    check res.audit.memoryResultsCount == 1
    check "mock_query" in res.audit.memoryQueries

  test "test_contextual_safety_runtime_memory_sandbox_dry_run_blocks_promotion_even_if_requested":
    let config = ContextualSafetyConfig(
      mode: csmMemorySandboxDryRun,
      root: root,
      policy: policy,
      allowPromotion: true, # Intentionally set to true
      memory: some(MemoryContextProvider(memProvider)),
      simulateExecution: true
    )
    let res = waitFor runDeepContextualMission(mission, config, baseAgent)
    check res.audit.promotionAttempted == false
