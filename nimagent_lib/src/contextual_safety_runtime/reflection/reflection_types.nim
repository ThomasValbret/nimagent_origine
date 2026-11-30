type
  ReflectionStage* = enum
    rsPreAgent,
    rsPreAction,
    rsPrePatch,
    rsPostTool,
    rsPostFailure,
    rsPreMemoryWrite,
    rsFinal

  ReflectionSeverity* = enum
    rsevInfo,
    rsevWarning,
    rsevError,
    rsevCritical

  ReflectionCheckKind* = enum
    rckGoalAlignment,
    rckContextSufficiency,
    rckRawEvidenceRequired,
    rckLossyDependency,
    rckGitStateRequired,
    rckTestsRequired,
    rckToolFailure,
    rckPolicyViolation,
    rckStaleView,
    rckMemoryWriteRisk,
    rckStopCondition

  ReflectionCheck* = object
    kind*: ReflectionCheckKind
    passed*: bool
    severity*: ReflectionSeverity
    message*: string
    relatedViewIds*: seq[string]
    relatedToolCallIds*: seq[string]

  ReflectionDecision* = enum
    rdContinue,
    rdNeedMoreContext,
    rdNeedRaw,
    rdNeedTests,
    rdNeedHumanApproval,
    rdRejectAction,
    rdStop

  Reflection* = object
    stage*: ReflectionStage
    checks*: seq[ReflectionCheck]
    decision*: ReflectionDecision
    summary*: string
    requiredTools*: seq[string]
    warnings*: seq[string]
