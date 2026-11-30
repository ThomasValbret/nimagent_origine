import std/[tables, options]
import ../core/context_types
import ../reflection/action_types

type
  PatchProposalStatus* = enum
    ppsDraft,
    ppsValidated,
    ppsRejected,
    ppsNeedsRaw,
    ppsNeedsTests,
    ppsNeedsApproval

  PatchHunk* = object
    targetPath*: string
    oldStart*: int
    oldEnd*: int
    oldContent*: string
    newContent*: string
    evidenceViewIds*: seq[string]
    reason*: string

  PatchProposal* = object
    id*: string
    targetPaths*: seq[string]
    baseHashes*: Table[string, ContentHash]
    hunks*: seq[PatchHunk]
    rationale*: string
    relatedTask*: string
    relatedAction*: ActionRequest
    evidenceViewIds*: seq[string]
    expectedTests*: seq[string]
    risks*: seq[string]
    createdBy*: string

  PatchValidationCheckKind* = enum
    pvcHasTargetPath,
    pvcPathAllowed,
    pvcHasRawEvidence,
    pvcRawCoversHunkRange,
    pvcBaseHashMatches,
    pvcNoEmptyPatch,
    pvcNoApplySideEffect,
    pvcRequiresTests,
    pvcNoDangerousPath

  PatchValidationCheck* = object
    kind*: PatchValidationCheckKind
    passed*: bool
    message*: string

  PatchValidationResult* = object
    status*: PatchProposalStatus
    checks*: seq[PatchValidationCheck]
    gate*: ActionGateResult
    warnings*: seq[string]

  PatchReviewSeverity* = enum
    prsInfo,
    prsWarning,
    prsError,
    prsCritical

  PatchReviewCheckKind* = enum
    prcProposalValidated,
    prcRawEvidenceCoverage,
    prcBaseHashChecked,
    prcHunkSizeReasonable,
    prcTouchesAllowedPaths,
    prcNoGeneratedOrCacheFiles,
    prcExpectedTestsPresent,
    prcRiskDeclared,
    prcRationalePresent,
    prcNoApplySideEffect

  PatchReviewCheck* = object
    kind*: PatchReviewCheckKind
    passed*: bool
    severity*: PatchReviewSeverity
    message*: string

  ExpectedTestKind* = enum
    etkNimFile,
    etkNimbleTest,
    etkManual,
    etkUnknown

  ExpectedTest* = object
    kind*: ExpectedTestKind
    path*: string
    commandPreview*: string
    reason*: string
    required*: bool

  ExpectedTestPlan* = object
    tests*: seq[ExpectedTest]
    canRunAutomatically*: bool
    requiresExecPermission*: bool
    warnings*: seq[string]

  PatchReviewDecision* = enum
    prdAcceptForProposal,
    prdNeedsRaw,
    prdNeedsTests,
    prdNeedsHumanApproval,
    prdReject

  PatchReviewResult* = object
    decision*: PatchReviewDecision
    checks*: seq[PatchReviewCheck]
    validation*: PatchValidationResult
    testPlan*: ExpectedTestPlan
    warnings*: seq[string]

  SandboxPatchApplyStatus* = enum
    spasApplied,
    spasFailed,
    spasRejected

  SandboxPatchApplyResult* = object
    status*: SandboxPatchApplyStatus
    changedPaths*: seq[string]
    sandboxId*: string

  SandboxTestStatus* = enum
    stsPassed,
    stsFailed,
    stsDenied,
    stsTimeout,
    stsSkipped,
    stsInvalidPlan,
    stsRunnerError

  SandboxTestRun* = object
    testName*: string
    commandPreview*: string
    exitCode*: int
    durationMs*: int
    stdoutExcerpt*: string
    stderrExcerpt*: string
    timedOut*: bool
    truncated*: bool
    status*: SandboxTestStatus
    warnings*: seq[string]

  SandboxTestReport* = object
    status*: SandboxTestStatus
    runs*: seq[SandboxTestRun]
    changedPaths*: seq[string]
    sandboxPath*: string
    warnings*: seq[string]
    error*: string

  PromotionDecision* = enum
    pdReady,
    pdNeedsTests,
    pdNeedsApproval,
    pdRejected,
    pdWorkspaceChanged,
    pdSandboxInvalid

  FilePromotionEntry* = object
    relativePath*: string
    workspacePath*: string
    sandboxPath*: string
    expectedBaseHash*: ContentHash
    currentWorkspaceHash*: ContentHash
    sandboxPatchedHash*: ContentHash
    workspaceMatchesBase*: bool

  PromotionPlan* = object
    decision*: PromotionDecision
    files*: seq[FilePromotionEntry]
    testsPassed*: bool
    requiresHumanApproval*: bool
    warnings*: seq[string]
    reason*: string

  PromotionStatus* = enum
    psPromoted,
    psDenied,
    psWorkspaceChanged,
    psIoError,
    psPartialFailure

  PromotionResult* = object
    status*: PromotionStatus
    changedPaths*: seq[string]
    backups*: seq[string]
    warnings*: seq[string]
    error*: string
