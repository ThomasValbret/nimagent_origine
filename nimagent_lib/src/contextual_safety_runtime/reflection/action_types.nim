import std/options
import ./reflection_types
import ../core/context_types

type
  ActionKind* = enum
    akAnswerOnly,
    akReadMoreContext,
    akProposePatch,
    akApplyPatch,
    akWriteFile,
    akRunTests,
    akRunCommand,
    akMemoryWrite,
    akSpawnSubAgent

  ActionRisk* = enum
    arLow,
    arMedium,
    arHigh,
    arCritical

  ActionRequest* = object
    kind*: ActionKind
    reason*: string
    targetPath*: string
    lineRange*: Option[LineRange]
    proposedContent*: string
    relatedViewIds*: seq[string]
    relatedToolCallIds*: seq[string]

  ActionGateDecision* = enum
    agAllow,
    agDeny,
    agNeedRaw,
    agNeedTests,
    agNeedApproval,
    agNeedMoreContext

  ActionGateResult* = object
    decision*: ActionGateDecision
    risk*: ActionRisk
    checks*: seq[ReflectionCheck]
    warnings*: seq[string]
    message*: string
