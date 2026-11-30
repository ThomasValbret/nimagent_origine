import std/[strutils, sets]
import ../core/context_types

type
  TaskKind* = enum
    tkCode,
    tkRefactor,
    tkDebug,
    tkTest,
    tkReview,
    tkArchitecture,
    tkDocs,
    tkLogs,
    tkSecurity,
    tkSearch,
    tkPlanning,
    tkCreative,
    tkTranslation,
    tkUnknown

  TaskProfile* = object
    primaryKind*: TaskKind
    kinds*: set[TaskKind]
    confidence*: float

    requiresRawForDecision*: bool
    requiresTests*: bool
    requiresGitState*: bool
    requiresSymbolMap*: bool

    allowsLossyViews*: bool
    allowsLLMSummary*: bool
    allowsWriteAccess*: bool
    allowsMemoryWrite*: bool

    preferredViews*: set[ContextViewKind]
    forbiddenViews*: set[ContextViewKind]
    notes*: seq[string]

proc routeIntent*(prompt: string): TaskProfile =
  var profile = TaskProfile(
    kinds: {},
    confidence: 1.0,
    requiresRawForDecision: false,
    requiresTests: false,
    requiresGitState: false,
    requiresSymbolMap: false,
    allowsLossyViews: true,
    allowsLLMSummary: true,
    allowsWriteAccess: false,
    allowsMemoryWrite: false,
    preferredViews: {},
    forbiddenViews: {},
    notes: @[]
  )

  let lowerPrompt = prompt.toLowerAscii()

  if "bug" in lowerPrompt or "erreur" in lowerPrompt or "traceback" in lowerPrompt or "crash" in lowerPrompt:
    profile.kinds.incl(tkDebug)
    
  if "corrige" in lowerPrompt or "implémente" in lowerPrompt or "code" in lowerPrompt:
    profile.kinds.incl(tkCode)
    
  if "test" in lowerPrompt or "regression" in lowerPrompt:
    profile.kinds.incl(tkTest)
    
  if "architecture" in lowerPrompt or "design" in lowerPrompt or "module" in lowerPrompt:
    profile.kinds.incl(tkArchitecture)
    
  if "doc" in lowerPrompt or "readme" in lowerPrompt:
    profile.kinds.incl(tkDocs)
    
  if "log" in lowerPrompt:
    profile.kinds.incl(tkLogs)
    
  if "traduis" in lowerPrompt:
    profile.kinds.incl(tkTranslation)

  if profile.kinds.card == 0:
    profile.kinds.incl(tkUnknown)
    profile.primaryKind = tkUnknown
  else:
    # Deterministic primary selection based on precedence
    if tkDebug in profile.kinds: profile.primaryKind = tkDebug
    elif tkCode in profile.kinds: profile.primaryKind = tkCode
    elif tkTest in profile.kinds: profile.primaryKind = tkTest
    elif tkArchitecture in profile.kinds: profile.primaryKind = tkArchitecture
    elif tkDocs in profile.kinds: profile.primaryKind = tkDocs
    elif tkLogs in profile.kinds: profile.primaryKind = tkLogs
    elif tkTranslation in profile.kinds: profile.primaryKind = tkTranslation

  # Set required flags based on kinds
  if tkDebug in profile.kinds or tkCode in profile.kinds:
    profile.requiresGitState = true
    profile.requiresTests = true

  if tkTranslation in profile.kinds:
    profile.requiresRawForDecision = true
    profile.forbiddenViews.incl(cvSkeleton)
    profile.forbiddenViews.incl(cvLLMSummary)

  return profile
