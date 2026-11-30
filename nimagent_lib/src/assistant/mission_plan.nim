import std/[tables]
import assistant_mission

type
  PlanStepKind* = enum
    pskClarify,
    pskMemorySearch,
    pskReadContext,
    pskSummarize,
    pskDelegateSubAgent,
    pskDraft,
    pskReview,
    pskPatchProposalDryRun,
    pskSandboxTest,
    pskAskUserApproval,
    pskFinalAnswer

  PlanStepStatus* = enum
    pssPlanned,
    pssSkipped,
    pssBlocked,
    pssCompleted

  MissionPlanStep* = object
    id*: string
    kind*: PlanStepKind
    title*: string
    rationale*: string
    requiredMode*: AssistantMode
    suggestedSwarmProfile*: string
    requiresApproval*: bool
    readOnly*: bool
    forbiddenActions*: seq[string]
    expectedOutput*: string
    targetPaths*: seq[string]
    contextViewKinds*: seq[string]
    maxFiles*: int
    status*: PlanStepStatus

  MissionPlan* = object
    id*: string
    missionId*: string
    userGoal*: string
    steps*: seq[MissionPlanStep]
    risks*: seq[string]
    missingInfo*: seq[string]
    stopConditions*: seq[string]
    warnings*: seq[string]
    audit*: Table[string, string]
