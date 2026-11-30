import std/[times, strutils, options, random]
import mission_plan

type
  ApprovalKind* = enum
    akContinuePlan,
    akRunSandboxTest,
    akApplyPatchToSandbox,
    akPromotePatch,
    akMemoryCommitSensitive,
    akUnknown

  ApprovalStatus* = enum
    apsPending,
    apsApproved,
    apsRejected,
    apsExpired,
    apsConsumed

  ApprovalRequest* = object
    id*: string
    missionId*: string
    sessionId*: string
    planStepId*: string
    kind*: ApprovalKind
    title*: string
    rationale*: string
    riskSummary*: string
    allowedAction*: string
    forbiddenActions*: seq[string]
    createdAt*: float
    expiresAt*: float
    status*: ApprovalStatus

  ApprovalDecision* = object
    requestId*: string
    approved*: bool
    reason*: string
    decidedAt*: float

  ApprovalToken* = object
    tokenId*: string
    requestId*: string
    allowedAction*: string
    planStepId*: string
    expiresAt*: float
    consumed*: bool

proc createApprovalRequest*(
  plan: MissionPlan,
  stepId: string,
  kind: ApprovalKind,
  rationale: string,
  sessionId: string = "",
  expirationSeconds: float = 3600.0
): ApprovalRequest =
  let now = epochTime()
  result = ApprovalRequest(
    id: "ar_" & $now & "_" & $rand(1000..9999),
    missionId: plan.id,
    sessionId: sessionId,
    planStepId: stepId,
    kind: kind,
    title: "Approbation: " & $kind,
    rationale: rationale,
    riskSummary: "Action nécessite une validation.",
    allowedAction: case kind:
      of akPromotePatch: "promote_patch"
      of akRunSandboxTest: "run_sandbox_test"
      of akApplyPatchToSandbox: "apply_patch_to_sandbox"
      of akMemoryCommitSensitive: "memory_commit"
      of akContinuePlan: "continue_plan"
      of akUnknown: "none",
    forbiddenActions: @["run_command", "spawn_subagent", "memory_write"],
    createdAt: now,
    expiresAt: now + expirationSeconds,
    status: apsPending
  )

proc approveRequest*(request: var ApprovalRequest, reason = ""): ApprovalToken =
  if request.status != apsPending:
    raise newException(ValueError, "ApprovalRequest n'est plus en attente.")
  let now = epochTime()
  if now > request.expiresAt:
    request.status = apsExpired
    raise newException(ValueError, "ApprovalRequest expirée.")
    
  request.status = apsApproved
  result = ApprovalToken(
    tokenId: "tok_" & $now & "_" & $rand(1000..9999),
    requestId: request.id,
    allowedAction: request.allowedAction,
    planStepId: request.planStepId,
    expiresAt: request.expiresAt,
    consumed: false
  )

proc rejectRequest*(request: var ApprovalRequest, reason = "") =
  if request.status != apsPending:
    raise newException(ValueError, "ApprovalRequest n'est plus en attente.")
  let now = epochTime()
  if now > request.expiresAt:
    request.status = apsExpired
  else:
    request.status = apsRejected

proc checkApprovalToken*(token: ApprovalToken, expectedAction: string, planStepId: string): bool =
  if token.consumed: return false
  if token.expiresAt < epochTime(): return false
  if token.allowedAction != expectedAction: return false
  if token.planStepId != planStepId: return false
  return true

proc consumeApprovalToken*(token: var ApprovalToken) =
  if not token.consumed:
    token.consumed = true
