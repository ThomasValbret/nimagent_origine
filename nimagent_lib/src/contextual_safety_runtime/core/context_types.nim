import std/[options, tables, times]
import ../../assistant/project_workspace_policy

type
  ContextViewKind* = enum
    cvRaw,
    cvTree,
    cvSkeleton,
    cvSymbols,
    cvDiff,
    cvRegexGrep,
    cvBM25,
    cvErrors,
    cvLogs,
    cvTestOutput,
    cvLLMSummary,
    cvHypothesis

  Lossiness* = enum
    lsNone,
    lsStructural,
    lsExtractive,
    lsLossy,
    lsSpeculative
  ContentHash* = object
    ## Invariant: This hash must represent the canonical source file in its entirety.
    ## It should NOT be the hash of only a read range.
    ## TODO: consider adding `rangeHash: Option[ContentHash]` for sub-ranges later.
    value*: string
  LineRange* = object
    first*: int
    last*: int

  ByteRange* = object
    first*: int
    last*: int

  SourceRef* = object
    path*: string
    contentHash*: ContentHash
    lineRange*: Option[LineRange]
    byteRange*: Option[ByteRange]
    gitCommit*: Option[string]

  Provenance* = object
    sources*: seq[SourceRef]
    generatedBy*: string
    generatedAt*: DateTime
    dependsOnViews*: seq[string]
    viewVersion*: int

  ViewLocatorKind* = enum
    vlReadRaw,
    vlReadRange,
    vlReadFunction,
    vlReadSymbol,
    vlReadDiff,
    vlReadLogRange,
    vlExternal

  ViewLocator* = object
    kind*: ViewLocatorKind
    toolName*: string
    args*: Table[string, string]
    reason*: string

  ContextView* = object
    id*: string
    kind*: ContextViewKind
    sourceUri*: Option[string]
    content*: string

    lossiness*: Lossiness
    isStale*: bool
    tokenEstimate*: int

    provenance*: Provenance
    locator*: Option[ViewLocator]

    generatedBy*: string
    metadata*: Table[string, string]
    warnings*: seq[string]

  ContextPolicy* = object
    maxInputTokens*: int
    maxOutputTokens*: int
    allowRaw*: bool
    allowLossy*: bool
    allowLLMSummary*: bool
    allowExternalMemory*: bool
    allowTools*: bool
    allowGitRead*: bool
    allowWrite*: bool
    allowPatch*: bool
    allowExec*: bool
    allowNetwork*: bool
    workspaceRoot*: string  ## Root directory for resolving relative paths in patches
    preferDeterministic*: bool
    fallbackToRaw*: bool
    requireCitations*: bool
    requireTests*: bool
    requireGitState*: bool
    requireHumanApproval*: bool
    projectBoundary*: Option[ProjectWorkspacePolicy]

proc `$`*(h: ContentHash): string = h.value
proc `==`*(a, b: ContentHash): bool = a.value == b.value
proc contentHash*(s: string): ContentHash = ContentHash(value: s)

# Utilitaires de validation
proc isFileBacked*(kind: ContextViewKind): bool =
  ## Détermine si une vue doit obligatoirement avoir une source fichier (non-LLM).
  kind in {
    cvRaw, cvTree, cvSkeleton, cvSymbols,
    cvDiff, cvRegexGrep, cvBM25, cvErrors,
    cvLogs, cvTestOutput
  }

proc isValid*(provenance: Provenance): bool =
  ## Vérifie si la provenance est correctement traçable (au moins une source ou une dépendance).
  if provenance.sources.len == 0 and provenance.dependsOnViews.len == 0:
    return false
  return true

proc isValid*(view: ContextView): bool =
  ## Vérifie qu'une vue respecte les garanties de traçabilité de notre architecture.
  ## Une vue "FileBacked" doit absolument lister ses sources.
  ## Toute vue (hors hypothèse) doit pouvoir revenir au brut via un locator.
  if isFileBacked(view.kind):
    if view.provenance.sources.len == 0:
      return false
  if view.kind != cvHypothesis and view.locator.isNone:
    return false
  return view.provenance.isValid()
