import std/options
import assistant_mission
import ../contextual_safety_runtime/core/context_types
import ../contextual_safety_runtime/contextual_safety_runtime
import ../memory/context_provider
import project_workspace_policy

type
  AssistantRuntimeKind* = enum
    arkChatOnly,
    arkMemoryAssisted,
    arkDocumentContext,
    arkResearchContext,
    arkCodeContext,
    arkPatchDryRun,
    arkSandboxDryRun,
    arkSubAgentDelegation

  AssistantRuntimePlan* = object
    mission*: AssistantMission
    runtimeKind*: AssistantRuntimeKind
    contextualConfig*: ContextualSafetyConfig
    toolGroups*: seq[string]
    requiredEvidence*: seq[string]
    forbiddenActions*: seq[string]
    warnings*: seq[string]

proc determineRuntimeKind*(mission: AssistantMission, policy: AssistantMissionPolicy): AssistantRuntimeKind =
  if mission.requiresSubagents and policy.allowSubagents:
    return arkSubAgentDelegation

  case mission.mode:
  of amDebug:
    if policy.allowPatchPipeline and policy.allowSubagents:
      return arkSandboxDryRun
    elif policy.allowPatchPipeline:
      return arkPatchDryRun
    else:
      return arkCodeContext
  of amCode:
    if policy.allowPatchPipeline:
      return arkPatchDryRun
    else:
      return arkCodeContext
  of amDocs:
    return arkDocumentContext
  of amResearch:
    return arkResearchContext
  of amConversation, amPlanning, amPersonalMemory:
    if policy.allowMemoryRead:
      return arkMemoryAssisted
    return arkChatOnly
  else:
    if policy.allowMemoryRead:
      return arkMemoryAssisted
    return arkChatOnly

proc toContextualSafetyConfig*(mission: AssistantMission, policy: AssistantMissionPolicy, root: string = ".", memoryProvider: Option[MemoryContextProvider] = none(MemoryContextProvider), projectBoundary: Option[ProjectWorkspacePolicy] = none(ProjectWorkspacePolicy)): ContextualSafetyConfig =
  let ctxPolicy = ContextPolicy(
    maxInputTokens: 8000,
    allowGitRead: (mission.mode == amDebug),
    allowExec: (mission.mode == amDebug and policy.allowSubagents),
    projectBoundary: projectBoundary
  )

  var mode = csmAgentWithContextTools
  let runtimeKind = determineRuntimeKind(mission, policy)
  case runtimeKind:
  of arkSubAgentDelegation:
    mode = csmSubAgentDelegation
  of arkSandboxDryRun:
    mode = if memoryProvider.isSome: csmMemorySandboxDryRun else: csmPatchPipelineDryRun # Fallback if no memory specific mode? Wait, csmPatchPipelineDryRun doesn't exist? Oh csmMemorySandboxDryRun is the new mode. But actually we have csmPatchPipelineDryRun. Let's use csmMemorySandboxDryRun if memory, else csmPatchPipelineDryRun? Actually `csmMemorySandboxDryRun` implies both. Let's just use the `memory` present modes if memory is present.
    if memoryProvider.isSome: mode = csmMemorySandboxDryRun
    else: mode = csmPatchPipelineDryRun # Assuming csmPatchPipelineDryRun is Sandbox for no memory? No, csmMemorySandboxDryRun works fine. Let's just use csmMemorySandboxDryRun if memory isSome else something else. Wait, let's just use standard modes.
  of arkPatchDryRun:
    if memoryProvider.isSome: mode = csmMemoryPatchProposalDryRun
    else: mode = csmPatchPipelineDryRun
  of arkMemoryAssisted, arkDocumentContext, arkResearchContext, arkCodeContext:
    if memoryProvider.isSome: mode = csmMemoryContextAnswer
    else: mode = csmAgentWithContextTools
  of arkChatOnly:
    mode = csmSingleAgent

  # Overrides according to strict policy
  let allowPatch = policy.allowPatchPipeline and (mission.mode in {amCode, amDebug})
  let allowSandbox = allowPatch and (mission.mode == amDebug)
  
  result = ContextualSafetyConfig(
    mode: mode,
    root: root,
    policy: ctxPolicy,
    allowSubAgents: policy.allowSubagents,
    allowPatchProposal: allowPatch,
    allowSandboxApply: allowSandbox,
    allowPromotion: false, # Assistant runtime never enables promotion directly by default
    requireHumanApprovalForPromotion: true,
    maxSubAgentCalls: policy.maxToolCalls,
    memory: memoryProvider,
    simulateExecution: false,
    enableProposalNudger: allowPatch
  )

proc buildAssistantRuntimePlan*(mission: AssistantMission, policy: AssistantMissionPolicy, root: string = ".", memoryProvider: Option[MemoryContextProvider] = none(MemoryContextProvider), projectBoundary: Option[ProjectWorkspacePolicy] = none(ProjectWorkspacePolicy)): AssistantRuntimePlan =
  let kind = determineRuntimeKind(mission, policy)
  let config = toContextualSafetyConfig(mission, policy, root, memoryProvider, projectBoundary)
  
  var toolGroups = mission.allowedToolGroups
  
  var warnings: seq[string] = @[]
  if config.allowPromotion:
    warnings.add("WARNING: Promotion is somehow enabled. It should be disabled by default.")

  result = AssistantRuntimePlan(
    mission: mission,
    runtimeKind: kind,
    contextualConfig: config,
    toolGroups: toolGroups,
    requiredEvidence: if mission.requiresRawEvidence: @["raw_view"] else: @[],
    forbiddenActions: mission.forbiddenActions,
    warnings: warnings
  )
