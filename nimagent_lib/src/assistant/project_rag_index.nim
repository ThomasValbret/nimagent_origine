import std/[strutils, options, times, os, json, tables]
import project_workspace, project_workspace_policy, project_context_cache

type
  ProjectRagChunkKind* = enum
    prcDoc,
    prcCodeSkeleton,
    prcSymbol,
    prcComment,
    prcTest,
    prcUnknown

  ProjectRagChunk* = object
    id*: string
    projectId*: string
    relativePath*: string
    kind*: ProjectRagChunkKind
    contentPreview*: string
    sourceHash*: string
    lineStart*: int
    lineEnd*: int
    nonCanonical*: bool
    stale*: bool

  ProjectRagSearchResult* = object
    chunkId*: string
    relativePath*: string
    score*: float
    kind*: ProjectRagChunkKind
    preview*: string
    stale*: bool
    nonCanonical*: bool

  ProjectRagIndex* = object
    projectId*: string
    chunks*: seq[ProjectRagChunk]
    builtAt*: float
    status*: string

proc initProjectRagIndex*(projectId: string): ProjectRagIndex =
  ProjectRagIndex(projectId: projectId, chunks: @[], builtAt: 0.0, status: "idle")

proc isIndexable*(policy: ProjectWorkspacePolicy, relativePath: string): bool =
  if not isProjectFileAllowed(policy, relativePath): return false
  if relativePath.endsWith(".env") or relativePath.endsWith(".key") or relativePath.endsWith(".pem"): return false
  if relativePath.endsWith(".db") or relativePath.endsWith(".sqlite"): return false
  if ".git" in relativePath or "nimcache" in relativePath or "build" in relativePath or "dist" in relativePath or "archives" in relativePath: return false
  return true

proc buildRagIndex*(workspace: ProjectWorkspace): ProjectRagIndex =
  let policy = ProjectWorkspacePolicy(workspace: workspace)
  var index = initProjectRagIndex(workspace.id)
  index.status = "building"
  for f in workspace.files:
    if isIndexable(policy, f.relativePath):
      # Dummy tokenizing: just index the path and maybe dummy skeleton
      var kind = prcUnknown
      if f.relativePath.endsWith(".md"): kind = prcDoc
      elif f.relativePath.endsWith(".nim"):
        if "test" in f.relativePath: kind = prcTest
        else: kind = prcCodeSkeleton
        
      # To keep it simple and avoid massive reads, we mock content preview by reading up to 10 lines
      var contentPreview = ""
      try:
        var i = 0
        for line in lines(workspace.rootPath / f.relativePath):
          contentPreview &= line & "\n"
          i += 1
          if i >= 10: break
      except:
        contentPreview = "Preview of " & f.relativePath
      index.chunks.add(ProjectRagChunk(
        id: "chunk_" & $index.chunks.len,
        projectId: workspace.id,
        relativePath: f.relativePath,
        kind: kind,
        contentPreview: contentPreview,
        sourceHash: $getFileInfo(workspace.rootPath / f.relativePath).lastWriteTime.toUnix(),
        lineStart: 1,
        lineEnd: 10,
        nonCanonical: true,
        stale: false
      ))
      
  index.builtAt = epochTime()
  index.status = "ready"
  return index

proc searchRagIndex*(index: var ProjectRagIndex, workspace: ProjectWorkspace, query: string): seq[ProjectRagSearchResult] =
  var results: seq[ProjectRagSearchResult] = @[]
  let qWords = query.toLowerAscii().split(" ")
  for i in 0 ..< index.chunks.len:
    # check if stale
    let fullPath = workspace.rootPath / index.chunks[i].relativePath
    var currentHash = ""
    if fileExists(fullPath):
      currentHash = $getFileInfo(fullPath).lastWriteTime.toUnix()
      
    index.chunks[i].stale = (currentHash != index.chunks[i].sourceHash)
    
    let chunk = index.chunks[i]
    var match = false
    for w in qWords:
      if w.len > 2 and (chunk.relativePath.toLowerAscii().contains(w) or chunk.contentPreview.toLowerAscii().contains(w)):
        match = true
        break
        
    if match:
      results.add(ProjectRagSearchResult(
        chunkId: chunk.id,
        relativePath: chunk.relativePath,
        score: 0.8,
        kind: chunk.kind,
        preview: chunk.contentPreview,
        stale: chunk.stale,
        nonCanonical: true
      ))
  return results
