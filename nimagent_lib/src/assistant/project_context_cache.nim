import std/[times, strutils, options, tables, sha1, os]

type
  CachedContextView* = object
    id*: string
    projectId*: string
    relativePath*: string
    viewKind*: string
    lineStart*: int
    lineEnd*: int
    sourceHashAtCreation*: string
    fileSizeAtCreation*: int
    createdAt*: string
    stale*: bool
    contentPreview*: string
    tokenEstimate*: int

  ContextCacheDecisionKind* = enum
    ccdHitFresh,
    ccdHitStale,
    ccdMiss,
    ccdDenied

  ContextCacheDecision* = object
    kind*: ContextCacheDecisionKind
    view*: Option[CachedContextView]
    warnings*: seq[string]

  ContextCacheRefreshStatus* = enum
    ccrRefreshed,
    ccrDenied,
    ccrStillStale,
    ccrNotFound,
    ccrForbiddenPath

  ContextCacheRefreshResult* = object
    status*: ContextCacheRefreshStatus
    stale*: bool
    warnings*: seq[string]

  ProjectContextCache* = ref object
    views*: Table[string, CachedContextView] # key is a composite of relPath_viewKind_lineStart_lineEnd

proc computeFileHash*(path: string): string =
  if fileExists(path):
    try:
      let content = readFile(path)
      return $SecureHash(secureHash(content))
    except:
      return ""
  return ""

proc getViewKey*(relativePath, viewKind: string, lineStart, lineEnd: int): string =
  result = relativePath & "_" & viewKind & "_" & $lineStart & "_" & $lineEnd

proc initProjectContextCache*(): ProjectContextCache =
  ProjectContextCache(views: initTable[string, CachedContextView]())

proc checkCachedViewFreshness*(cached: CachedContextView, rootPath: string): bool =
  let fullPath = rootPath / cached.relativePath
  if not fileExists(fullPath):
    return false
  let currentSize = getFileSize(fullPath)
  if currentSize != cached.fileSizeAtCreation:
    return false
  let currentHash = computeFileHash(fullPath)
  if currentHash != cached.sourceHashAtCreation:
    return false
  return true

proc cacheContextView*(cache: ProjectContextCache, projectId, rootPath, relativePath, viewKind: string, lineStart, lineEnd: int, contentPreview: string, tokenEstimate: int): string =
  let fullPath = rootPath / relativePath
  if not fileExists(fullPath):
    return ""
    
  let key = getViewKey(relativePath, viewKind, lineStart, lineEnd)
  let hash = computeFileHash(fullPath)
  let size = getFileSize(fullPath)
  
  let cv = CachedContextView(
    id: "cv_" & $getTime().toUnix() & "_" & $cache.views.len,
    projectId: projectId,
    relativePath: relativePath,
    viewKind: viewKind,
    lineStart: lineStart,
    lineEnd: lineEnd,
    sourceHashAtCreation: hash,
    fileSizeAtCreation: int(size),
    createdAt: $now(),
    stale: false,
    contentPreview: contentPreview,
    tokenEstimate: tokenEstimate
  )
  
  cache.views[key] = cv
  return cv.id

proc invalidateFileViews*(cache: ProjectContextCache, relativePath: string) =
  for k, v in cache.views.mpairs:
    if v.relativePath == relativePath:
      v.stale = true

proc listCachedViews*(cache: ProjectContextCache): seq[CachedContextView] =
  result = @[]
  for k, v in cache.views.pairs:
    result.add(v)

proc updateFreshness*(cache: ProjectContextCache, rootPath: string) =
  for k, v in cache.views.mpairs:
    if not v.stale:
      if not checkCachedViewFreshness(v, rootPath):
        v.stale = true

proc staleViewsForPath*(cache: ProjectContextCache, relativePath: string): seq[CachedContextView] =
  result = @[]
  for k, v in cache.views.pairs:
    if v.relativePath == relativePath and v.stale:
      result.add(v)

proc requireFreshView*(cache: ProjectContextCache, path: string, viewKind: string): ContextCacheDecision =
  result = ContextCacheDecision(kind: ccdMiss, view: none(CachedContextView), warnings: @[])
  for k, v in cache.views.pairs:
    if v.relativePath == path and v.viewKind == viewKind:
      if not v.stale:
        result.kind = ccdHitFresh
        result.view = some(v)
        return
      else:
        result.kind = ccdHitStale
        result.view = some(v)
        result.warnings.add("Cached view is stale.")

