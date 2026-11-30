import std/[strutils, times]
import project_context_cache

type
  ProjectWorkspaceStatus* = enum
    pwsReady,
    pwsInvalid,
    pwsDenied,
    pwsTooLarge,
    pwsNeedsScan

  ProjectFileKind* = enum
    pfkCode,
    pfkDoc,
    pfkConfig,
    pfkTest,
    pfkBuild,
    pfkUnknown

  ProjectFileRef* = object
    relativePath*: string
    kind*: ProjectFileKind
    sizeBytes*: int
    contentHash*: string
    allowed*: bool
    ignoredReason*: string

  ProjectWorkspace* = object
    id*: string
    sessionId*: string
    rootPath*: string
    status*: ProjectWorkspaceStatus
    files*: seq[ProjectFileRef]
    ignoredPaths*: seq[string]
    warnings*: seq[string]
    createdAt*: string
    updatedAt*: string
    contextCache*: ProjectContextCache

proc initProjectWorkspace*(sessionId: string, rootPath: string): ProjectWorkspace =
  ProjectWorkspace(
    id: "pw_" & $getTime().toUnix(),
    sessionId: sessionId,
    rootPath: rootPath,
    status: pwsNeedsScan,
    files: @[],
    ignoredPaths: @[],
    warnings: @[],
    createdAt: $now(),
    updatedAt: $now(),
    contextCache: initProjectContextCache()
  )
