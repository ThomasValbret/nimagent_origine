type
  MemoryCandidateKind* = enum
    mckPreference,
    mckHabit,
    mckProjectFact,
    mckTechnicalDecision,
    mckEpisodic,
    mckUserInstruction,
    mckSensitive,
    mckSecret,
    mckUnknown

  MemoryScope* = enum
    msSession,
    msPersonal,
    msProject,
    msTechnical,
    msFamilyOrShared,
    msGlobal

  MemoryWriteDecision* = enum
    mwdAllow,
    mwdAskUser,
    mwdDeny,
    mwdEphemeralOnly,
    mwdNeedsMoreContext

  MemoryCandidate* = object
    kind*: MemoryCandidateKind
    scope*: MemoryScope
    content*: string
    sourcePrompt*: string
    confidence*: float
    sensitivity*: int
    expiryHint*: string
    rationale*: string
    tags*: seq[string]

  MemoryWriteGateResult* = object
    decision*: MemoryWriteDecision
    candidate*: MemoryCandidate
    warnings*: seq[string]
    reason*: string
