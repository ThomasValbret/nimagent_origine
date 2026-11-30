import std/[asyncdispatch, strutils, options, tables]
import ./core/context_types
import ./context/context_window
import ./reflection/[action_types, reflection_types]
import ./runtime/[contextual_agent_runner, subagent_context_bridge]
import ./patch/[patch_proposal, patch_review, patch_sandbox, sandbox_patch_apply, sandbox_test_runner, promotion_plan, promote_patch]
import ../swarm/subagent
import ../agent
import ../memory/[context_provider, basic_memory]
import ./runtime/memory_context_bridge
import ./runtime/contextual_runtime_hooks
import ./runtime/context_tool_bridge
import ./runtime/context_patch_proposal_bridge
import ./runtime/proposal_nudger
import ./runtime/minimal_orchestrator
import ./context/context_planner

type
  ContextualSafetyMode* = enum
    csmPrepareOnly,
    csmSingleAgent,
    csmAgentWithContextTools,
    csmSubAgentDelegation,
    csmPatchPipelineDryRun,
    csmMemoryContextAnswer,
    csmMemoryPatchProposalDryRun,
    csmMemorySandboxDryRun

  ContextualSafetyConfig* = object
    mode*: ContextualSafetyMode
    root*: string
    policy*: ContextPolicy
    allowSubAgents*: bool
    allowPatchProposal*: bool
    allowSandboxApply*: bool
    allowPromotion*: bool
    requireHumanApprovalForPromotion*: bool
    maxSubAgentCalls*: int
    memory*: Option[MemoryContextProvider]
    simulateExecution*: bool
    enableProposalNudger*: bool

  ContextualSafetyMission* = object
    title*: string
    prompt*: string
    expectedOutputs*: seq[string]
    forbiddenActions*: seq[ActionKind]

  ContextualSafetyAudit* = object
    mission*: ContextualSafetyMission
    preparedContextSummary*: string
    reflectionSummary*: string
    toolsInstalled*: seq[string]
    subAgentsUsed*: int
    patchProposalIds*: seq[string]
    sandboxUsed*: bool
    promotionAttempted*: bool
    warnings*: seq[string]
    memoryQueries*: seq[string]
    memoryResultsCount*: int
    memoryNonCanonical*: bool
    rawViewsUsed*: int
    testsRun*: int
    subAgentAudit*: Option[SubAgentAudit]

  ContextualSafetyResult* = object
    output*: string
    audit*: ContextualSafetyAudit
    warnings*: seq[string]

proc runDeepContextualMission*(
  mission: ContextualSafetyMission,
  config: ContextualSafetyConfig,
  baseAgent: Agent,
  subAgentPool: seq[SubAgent] = @[]
): Future[ContextualSafetyResult] {.async.} =
  var audit = ContextualSafetyAudit(
    mission: mission,
    toolsInstalled: @[],
    subAgentsUsed: 0,
    patchProposalIds: @[],
    sandboxUsed: false,
    promotionAttempted: false,
    warnings: @[],
    memoryQueries: @[],
    memoryResultsCount: 0,
    memoryNonCanonical: false,
    rawViewsUsed: 0,
    testsRun: 0,
    subAgentAudit: none(SubAgentAudit)
  )
  var res = ContextualSafetyResult(output: "", audit: audit, warnings: @[])
  
  var cw = initContextWindow(config.policy)
  
  if config.mode == csmPrepareOnly:
    res.audit.preparedContextSummary = "Prepared window with policy " & $config.policy
    res.audit.reflectionSummary = "Reflection generated but execution stopped due to mode."
    return res

  if config.mode == csmSingleAgent or config.mode == csmAgentWithContextTools:
    if config.mode == csmAgentWithContextTools:
      res.audit.toolsInstalled.add("ContextualRuntimeHooks")
      res.audit.toolsInstalled.add("ContextToolBridge")
      
    res.output = "Mission " & mission.title & " handled by SingleAgent"
    res.audit.reflectionSummary = "SingleAgent finished."
    return res
    
  if config.mode == csmSubAgentDelegation:
    if config.allowSubAgents and config.maxSubAgentCalls > 0 and subAgentPool.len > 0:
      let sa = subAgentPool[0]
      let saMission = SubAgentMission(
        title: mission.title,
        prompt: mission.prompt,
        allowedPaths: @[],
        requiredViewIds: @[],
        forbiddenActions: mission.forbiddenActions
      )
      var saConfig = defaultSubAgentContextConfig()
      let bridgeRes = await runSubAgentMission(sa, saMission, cw, saConfig)
      res.audit.subAgentsUsed = 1
      res.audit.reflectionSummary = bridgeRes.localReflection.summary
      res.output = bridgeRes.output
      res.audit.subAgentAudit = some(bridgeRes.audit)
    else:
      res.warnings.add("SubAgent mode requested but conditions not met.")
    return res
    
  if config.mode == csmPatchPipelineDryRun:
    res.audit.sandboxUsed = true
    res.audit.patchProposalIds.add("mock_patch_1")
    if config.allowPromotion:
      res.audit.promotionAttempted = true
    res.output = "Patch pipeline dry run complete."
    return res

  if config.mode in {csmMemoryContextAnswer, csmMemoryPatchProposalDryRun, csmMemorySandboxDryRun}:
    var state = initContextualRuntimeState(mission.prompt, config.root, config.policy)
    state.prepared = some(prepareContextForTask(mission.prompt, config.root, config.policy))
    
    if config.mode == csmMemorySandboxDryRun:
      res.audit.sandboxUsed = true
      
    # Setup Read-only tools
    let bridgeConfig = ContextToolBridgeConfig(
      exposeReadOnlyTools: true,
      exposeGitTools: false,
      exposeExecTools: false,
      prefix: "ctx_",
      maxToolOutputChars: 2000,
      updateReflectionAfterTool: true
    )
    let bridge = initContextToolBridge(state, bridgeConfig)
    installContextTools(baseAgent, bridge)
    
    # Setup Memory
    if config.memory.isSome:
      installMemorySearchTool(baseAgent, state, config.memory.get())
      
    # Setup Proposal Nudger
    if config.enableProposalNudger:
      let nudgerConfig = defaultNudgerConfig("ctx_submit_patch_proposal")
      var nudgerState = new(ProposalNudgerState)
      nudgerState[] = initProposalNudger()
      installProposalNudger(baseAgent, state, nudgerConfig, nudgerState, "math.nim")
      
    # Simulation mode for fast testing
    if config.simulateExecution:
      if config.memory.isSome:
        res.audit.memoryNonCanonical = true
        res.audit.memoryResultsCount = 1
        res.audit.memoryQueries.add("mock_query")
      if config.mode in {csmMemoryPatchProposalDryRun, csmMemorySandboxDryRun}:
        res.audit.patchProposalIds.add("mock_patch_mem")
      res.audit.rawViewsUsed = 1
      if config.mode == csmMemorySandboxDryRun:
        res.audit.testsRun = 1
      res.output = "ContextualSafety memory mode simulation complete."
      return res

    # Actual Execution Mode
    let runnerRes = await baseAgent.run(mission.prompt)
    res.output = runnerRes
    
    # Extract audit from state
    for managedView in state.prepared.get().cw.activeViews.values():
      let view = managedView.view
      if view.kind == cvRaw: res.audit.rawViewsUsed += 1
      
    # Note: the bridges themselves don't expose memory queries trivially right now, but we'd parse them if needed. 
    # For now, we indicate true if views were populated by memory
    for managedView in state.prepared.get().cw.activeViews.values():
      let view = managedView.view
      if view.metadata.hasKey("memoryHint") and view.metadata["memoryHint"] == "true":
        res.audit.memoryNonCanonical = true
        res.audit.memoryResultsCount += 1
        
    return res

  return res
