import std/[os, strutils, times]
import project_workspace, mission_workspace

const AllowedExtensions = [".nim", ".nims", ".nimble", ".md", ".txt", ".json", ".toml", ".yaml"]
const IgnoredDirs = [".git", "nimcache", ".cache", "build", "dist", "node_modules", "vendor", "target", "__pycache__"]
const IgnoredExtensions = [".key", ".pem", ".sqlite", ".db", ".zip", ".tar", ".gz", ".env"]

proc getFileKind*(path: string): ProjectFileKind =
  let ext = path.splitFile().ext
  if "test" in path.splitFile().name: return pfkTest
  if ext in [".nim", ".nims"]: return pfkCode
  if ext in [".md", ".txt"]: return pfkDoc
  if ext in [".json", ".toml", ".yaml"]: return pfkConfig
  if ext == ".nimble": return pfkBuild
  return pfkUnknown

proc isPathAllowed*(path: string, isDir: bool): tuple[allowed: bool, reason: string] =
  let parts = path.split(DirSep)
  for part in parts:
    if part in IgnoredDirs:
      return (false, "Ignored directory: " & part)
    if part == ".env":
      return (false, "Secrets not allowed")
  
  if not isDir:
    let ext = path.splitFile().ext
    if ext in IgnoredExtensions or path.splitFile().name == ".env":
      return (false, "Forbidden extension/file")
    
    if ext notin AllowedExtensions and not path.splitFile().name.startsWith("README"):
      return (false, "Extension not explicitly allowed")
      
  return (true, "")

proc scanProjectWorkspace*(workspace: var ProjectWorkspace) =
  workspace.files = @[]
  workspace.ignoredPaths = @[]
  workspace.warnings = @[]
  
  if not workspace.rootPath.startsWith("/"): # Simple path traversal block
    workspace.status = pwsDenied
    workspace.warnings.add("Invalid root path (must be absolute)")
    return
    
  if workspace.rootPath in ["/", "/home", "/root"]:
    workspace.status = pwsDenied
    workspace.warnings.add("Root path too generic/sensitive")
    return
    
  if workspace.rootPath.contains(".."):
    workspace.status = pwsDenied
    workspace.warnings.add("Path traversal detected")
    return
    
  if not dirExists(workspace.rootPath):
    workspace.status = pwsInvalid
    workspace.warnings.add("Root path does not exist")
    return

  for path in walkDirRec(workspace.rootPath, yieldFilter = {pcFile, pcDir}):
    let relPath = path.relativePath(workspace.rootPath)
    let isDir = dirExists(path)
    
    let (allowed, reason) = isPathAllowed(relPath, isDir)
    
    if not allowed:
      if isDir:
        workspace.ignoredPaths.add(relPath & "/")
      else:
        workspace.ignoredPaths.add(relPath)
      continue
      
    if not isDir:
      let size = getFileSize(path)
      if size > 1024 * 1024: # 1MB max size for index inclusion
        workspace.ignoredPaths.add(relPath)
        workspace.warnings.add("File too large: " & relPath)
        continue
        
      workspace.files.add(ProjectFileRef(
        relativePath: relPath,
        kind: getFileKind(relPath),
        sizeBytes: int(size),
        contentHash: "",
        allowed: true,
        ignoredReason: ""
      ))
      
  workspace.status = pwsReady
  workspace.updatedAt = $now()

proc renderProjectTreeSummary*(workspace: ProjectWorkspace): string =
  var lines = @["Project Tree Summary [" & workspace.rootPath & "]"]
  lines.add("Status: " & $workspace.status)
  lines.add("Files scanned: " & $workspace.files.len)
  lines.add("Ignored paths: " & $workspace.ignoredPaths.len)
  
  var treeLines: seq[string] = @[]
  for f in workspace.files:
    treeLines.add("  " & f.relativePath & " (" & $f.kind & ", " & $f.sizeBytes & "b)")
    
  if treeLines.len > 0:
    lines.add("Allowed Files:")
    lines.add(treeLines)
    
  if workspace.warnings.len > 0:
    lines.add("Warnings:")
    for w in workspace.warnings:
      lines.add("  - " & w)
      
  return lines.join("\n")

proc projectWorkspaceToContextSeed*(workspace: ProjectWorkspace): seq[WorkspaceItem] =
  result = @[]
  if workspace.status == pwsReady:
    result.add(WorkspaceItem(
      kind: wikContextView,
      title: "Project Workspace Tree",
      content: renderProjectTreeSummary(workspace),
      sourcePath: workspace.rootPath
    ))
