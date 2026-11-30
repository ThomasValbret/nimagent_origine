import std/[strutils, options]
import intent_priority

export AssistantMode, AssistantIntentSignal, AssistantIntentDecision, analyzeAssistantIntent

type
  AssistantMissionPolicy* = object
    allowMemoryRead*: bool
    allowMemoryWriteCandidate*: bool
    allowFilesystemRead*: bool
    allowPatchPipeline*: bool
    allowExternalNetwork*: bool
    allowSubagents*: bool
    maxToolCalls*: int
    maxIterations*: int

  AssistantMission* = object
    id*: string
    userPrompt*: string
    mode*: AssistantMode
    title*: string
    expectedOutputs*: seq[string]
    allowedToolGroups*: seq[string]
    forbiddenActions*: seq[string]
    requiresMemory*: bool
    requiresRawEvidence*: bool
    requiresExternalAction*: bool
    requiresHumanApproval*: bool
    requiresSubagents*: bool
    requestedProfile*: string

proc determineAssistantMode*(prompt: string): AssistantMode =
  ## Determine the AssistantMode based on the intent priority matrix.
  return analyzeAssistantIntent(prompt).primaryMode

proc buildMissionPolicy*(mode: AssistantMode): AssistantMissionPolicy =
  ## Constructs the base policy according to the assistant mode.
  case mode:
  of amDocs:
    result = AssistantMissionPolicy(
      allowMemoryRead: true,
      allowMemoryWriteCandidate: false,
      allowFilesystemRead: true,
      allowPatchPipeline: false,
      allowExternalNetwork: false,
      allowSubagents: true,
      maxToolCalls: 10,
      maxIterations: 5
    )
  of amPlanning:
    result = AssistantMissionPolicy(
      allowMemoryRead: true,
      allowMemoryWriteCandidate: true,
      allowFilesystemRead: false,
      allowPatchPipeline: false,
      allowExternalNetwork: false,
      allowSubagents: true,
      maxToolCalls: 5,
      maxIterations: 3
    )
  of amDebug:
    result = AssistantMissionPolicy(
      allowMemoryRead: true,
      allowMemoryWriteCandidate: false,
      allowFilesystemRead: true,
      allowPatchPipeline: true,
      allowExternalNetwork: false,
      allowSubagents: true,
      maxToolCalls: 20,
      maxIterations: 10
    )
  of amCode:
    result = AssistantMissionPolicy(
      allowMemoryRead: true,
      allowMemoryWriteCandidate: false,
      allowFilesystemRead: true,
      allowPatchPipeline: true,
      allowExternalNetwork: false,
      allowSubagents: true,
      maxToolCalls: 15,
      maxIterations: 8
    )
  of amPersonalMemory:
    result = AssistantMissionPolicy(
      allowMemoryRead: true,
      allowMemoryWriteCandidate: true,
      allowFilesystemRead: false,
      allowPatchPipeline: false,
      allowExternalNetwork: false,
      allowSubagents: false,
      maxToolCalls: 5,
      maxIterations: 3
    )
  else:
    # Conservative default
    result = AssistantMissionPolicy(
      allowMemoryRead: true,
      allowMemoryWriteCandidate: false,
      allowFilesystemRead: false,
      allowPatchPipeline: false,
      allowExternalNetwork: false,
      allowSubagents: false,
      maxToolCalls: 5,
      maxIterations: 3
    )

proc buildAssistantMission*(prompt: string, id: string = "mission_001"): AssistantMission =
  let mode = determineAssistantMode(prompt)
  var requiresMemory = false
  var requiresRawEvidence = false
  var requiresExternalAction = false
  var requiresHumanApproval = false
  var allowedToolGroups: seq[string] = @[]
  var title = "Assistant Mission"

  let lowerPrompt = prompt.toLowerAscii()
  let isSimpleWriting = lowerPrompt.contains("prépare") or lowerPrompt.contains("écris") or lowerPrompt.contains("rédige")
  let hasSubAgentKeywords = lowerPrompt.contains("review") or lowerPrompt.contains("revue") or 
                          lowerPrompt.contains("analyse documentaire") or lowerPrompt.contains("résume") or
                          lowerPrompt.contains("critique") or lowerPrompt.contains("vérifie") or
                          lowerPrompt.contains("hypothèse") or lowerPrompt.contains("audit") or
                          lowerPrompt.contains("indépendante")
  
  let requiresSubagents = hasSubAgentKeywords and not isSimpleWriting

  case mode:
  of amDocs:
    requiresMemory = true
    requiresRawEvidence = true
    allowedToolGroups = @["fs_read", "memory_read"]
    title = "Documentation Analysis"
  of amPlanning:
    requiresMemory = true
    allowedToolGroups = @["memory_read", "memory_write"]
    title = "Planning & Organization"
  of amDebug:
    requiresMemory = true
    requiresRawEvidence = true
    requiresExternalAction = true
    requiresHumanApproval = true # Patch applications require approval
    allowedToolGroups = @["fs_read", "patch", "memory_read", "tests"]
    title = "Bug Fix Mission"
  of amPersonalMemory:
    requiresMemory = true
    allowedToolGroups = @["memory_write", "memory_read"]
    title = "Personal Memory Update"
  of amCode:
    requiresMemory = true
    requiresRawEvidence = true
    requiresHumanApproval = true
    allowedToolGroups = @["fs_read", "patch", "memory_read"]
    title = "Code Implementation"
  else:
    allowedToolGroups = @["memory_read"]
    title = "Conversation"

  result = AssistantMission(
    id: id,
    userPrompt: prompt,
    mode: mode,
    title: title,
    expectedOutputs: @[],
    allowedToolGroups: allowedToolGroups,
    forbiddenActions: @[],
    requiresMemory: requiresMemory,
    requiresRawEvidence: requiresRawEvidence,
    requiresExternalAction: requiresExternalAction,
    requiresHumanApproval: requiresHumanApproval,
    requiresSubagents: requiresSubagents
  )
