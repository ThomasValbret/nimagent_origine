import std/[os, strutils, times]
import ../../core/security

type
  PatchSandbox* = object
    workspacePath*: string
    sandboxPath*: string
    id*: string
    active*: bool

const ExcludedDirs = [".git", "nimcache", ".cache", "build", "dist", "htmldocs"]

proc isExcluded*(name: string): bool =
  let norm = name.toLowerAscii()
  for ex in ExcludedDirs:
    if norm == ex:
      return true
  return false

proc copyWorkspaceToSandbox*(srcDir, destDir: string) =
  createDir(destDir)
  for kind, path in walkDir(srcDir):
    let name = extractFilename(path)
    if isExcluded(name):
      continue
      
    let target = destDir / name
    if kind == pcDir or kind == pcLinkToDir:
      copyWorkspaceToSandbox(path, target)
    else:
      copyFile(path, target)

proc initSandbox*(workspacePath: string, id: string = ""): PatchSandbox =
  if containsPathTraversal(workspacePath):
    raise newException(ValueError, "Workspace path contains traversal: " & workspacePath)
    
  let absWorkspace = absolutePath(workspacePath)
  if not dirExists(absWorkspace):
    raise newException(ValueError, "Workspace does not exist: " & absWorkspace)
    
  let safeId = if id == "": "sandbox_" & $toUnix(getTime()) else: "sandbox_" & id
  let sandboxPath = getTempDir() / safeId
  
  if dirExists(sandboxPath):
    removeDir(sandboxPath)
    
  copyWorkspaceToSandbox(absWorkspace, sandboxPath)
  
  return PatchSandbox(
    workspacePath: absWorkspace,
    sandboxPath: sandboxPath,
    id: safeId,
    active: true
  )

proc destroySandbox*(sandbox: var PatchSandbox) =
  if sandbox.active and dirExists(sandbox.sandboxPath):
    removeDir(sandbox.sandboxPath)
    sandbox.active = false
