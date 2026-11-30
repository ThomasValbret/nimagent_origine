# ==============================================================================
# NimAgent - Public API Errors
# ==============================================================================

type
  PublicErrorKind* = enum
    pekInvalidConfiguration,
    pekProviderUnavailable,
    pekModelBlocked,
    pekProjectNotAttached,
    pekProjectBoundaryViolation,
    pekMemoryRejected,
    pekApprovalRequired,
    pekStaleEvidence,
    pekBlockedByPolicy,
    pekJobNotFound,
    pekInvalidJobState,
    pekInternalFailure

  NimAgentPublicError* = ref object of CatchableError
    kind*: PublicErrorKind

proc newPublicError*(kind: PublicErrorKind, msg: string): NimAgentPublicError =
  result = NimAgentPublicError(kind: kind, msg: msg)
