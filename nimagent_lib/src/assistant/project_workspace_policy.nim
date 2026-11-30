import std/[strutils, os, options]
import project_workspace

type ProjectPathDecisionKind* = enum
  ppdAllow,
  ppdDenyOutsideRoot,
  ppdDenyIgnored,
  ppdDenyUnknownFile,
  ppdDenyForbiddenPath

type ProjectPathDecision* = object
  kind*: ProjectPathDecisionKind
  reason*: string

type ProjectWorkspacePolicy* = object
  workspace*: ProjectWorkspace

proc isPathInsideProject*(policy: ProjectWorkspacePolicy, path: string): bool =
  let root = policy.workspace.rootPath
  var absolutePath = path
  if not absolutePath.isAbsolute():
    absolutePath = root / path
  return absolutePath.startsWith(root) and not absolutePath.contains("..")

proc isProjectFileAllowed*(policy: ProjectWorkspacePolicy, path: string): bool =
  let root = policy.workspace.rootPath
  var absolutePath = path
  if not absolutePath.isAbsolute():
    absolutePath = root / path
    
  if not isPathInsideProject(policy, absolutePath):
    return false
    
  let relPath = absolutePath.relativePath(root)
  for f in policy.workspace.files:
    if f.relativePath == relPath and f.allowed:
      return true
      
  return false

proc validateProjectToolPath*(policy: ProjectWorkspacePolicy, path: string): ProjectPathDecision =
  let root = policy.workspace.rootPath
  var absolutePath = path
  if not absolutePath.isAbsolute():
    absolutePath = root / path
    
  if not isPathInsideProject(policy, absolutePath):
    return ProjectPathDecision(kind: ppdDenyOutsideRoot, reason: "Path is outside of project root")
    
  let relPath = absolutePath.relativePath(root)
  
  for ignored in policy.workspace.ignoredPaths:
    if relPath == ignored or relPath.startsWith(ignored):
      return ProjectPathDecision(kind: ppdDenyIgnored, reason: "Path is ignored by project ingestion rules")
      
  # Exception for some implicit paths we might want to allow, but strictly we enforce workspace presence
  for f in policy.workspace.files:
    if f.relativePath == relPath:
      if f.allowed:
        return ProjectPathDecision(kind: ppdAllow, reason: "Allowed")
      else:
        return ProjectPathDecision(kind: ppdDenyForbiddenPath, reason: "Path explicitly not allowed")
        
  return ProjectPathDecision(kind: ppdDenyUnknownFile, reason: "File not tracked in ProjectWorkspace")
