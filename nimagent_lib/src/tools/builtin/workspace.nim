## Workspace Tool - Safe File Operations
## Sandbox-safe file operations for agent outputs
## Safety rules per SDK spec section 3.2:
## - explicit workspace_root required
## - absolute paths rejected
## - .. traversal rejected
## - hidden files rejected by default
## - max bytes capped
## - overwrite disabled by default
## - no delete/chmod/move/rename in v0.1

import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import ../permissions
import std/[times, os, strutils, paths, httpclient]

var defaultWorkspaceRoot* = os.getCurrentDir() / "workspace"
  ## Root workspace par defaut. Modifiable avant utilisation.
  ## Exemple: `defaultWorkspaceRoot = "./mon_projet"`

proc setWorkspaceRoot*(path: string) =
  ## Change le workspace root par defaut pour tous les outils workspace.
  defaultWorkspaceRoot = absolutePath(path)

proc getWorkspaceRoot*(): string =
  ## Retourne le workspace root courant.
  result = defaultWorkspaceRoot

type
  WorkspaceConfig* = object
    root*: string
    maxReadBytes*: int
    maxWriteBytes*: int
    allowOverwrite*: bool
    allowHidden*: bool
    maxDepth*: int
    maxFiles*: int

proc validateWorkspacePath*(config: WorkspaceConfig, path: string): tuple[
    isValid: bool, error: string] =
  ## Validates path against workspace safety rules

  # Reject absolute paths
  if isAbsolute(path):
    return (false, "Absolute paths are not allowed. Use relative paths within the workspace.")

  # Reject .. traversal
  if ".." in path:
    return (false, "Path traversal (..) is not allowed.")

  # Reject hidden files by default
  if not config.allowHidden:
    let parts = path.split({DirSep, '/'})
    for part in parts:
      if part.len > 0 and part[0] == '.' and part != "." and part != "..":
        return (false, "Hidden files/directories are not allowed by default.")

  # Check final path is within workspace
  let fullPath = absolutePath(config.root / path)
  let workspaceRoot = absolutePath(config.root)

  if not fullPath.startsWith(workspaceRoot):
    return (false, "Path escapes workspace root.")

  return (true, "")

llmTool "List files in the workspace directory. Returns a JSON array of file entries with name, size, and modified time. Respects maxDepth and maxFiles limits.":
  proc workspaceListInternal(
    path: string = ".",
    includeHidden: bool = false
  ): Future[string] {.async.} =
    ## List workspace files with safety constraints
    try:
      let config = WorkspaceConfig(
        root: defaultWorkspaceRoot,
        maxReadBytes: 1024 * 1024,  # 1MB
        maxWriteBytes: 1024 * 1024, # 1MB
        allowOverwrite: false,
        allowHidden: includeHidden,
        maxDepth: 3,
        maxFiles: 100
      )

      # Ensure workspace exists
      if not dirExists(config.root):
        createDir(config.root)

      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid:
        return "Error: " & errorMsg

      let fullPath = config.root / path

      if not dirExists(fullPath):
        return "Error: Directory does not exist: " & path

      var entries: seq[JsonNode] = @[]
      var fileCount = 0

      for kind, entryPath in walkDir(fullPath):
        if fileCount >= config.maxFiles:
          break

        let entryName = extractFilename(entryPath)

        # Skip hidden unless allowed
        if not config.allowHidden and entryName.len > 0 and entryName[0] == '.':
          continue

        let entry = %*{
          "name": entryName,
          "type": (if kind == pcDir: "directory" else: "file"),
          "size": (if kind == pcFile: getFileSize(entryPath) else: 0),
          "modified": (if kind == pcFile: times.format(times.local(
              getLastModificationTime(entryPath)),
              "yyyy-MM-dd HH:mm:ss") else: "")
        }

        entries.add(entry)
        fileCount += 1

      return $ %*entries
    except CatchableError as e:
      return "Error listing workspace: " & e.msg

proc workspaceListTool*(perms: ToolPermissions = defaultSafePermissions()): Tool =
  result = workspaceListInternalTool()
  result.name = "workspaceList"
  result.permissions = perms

llmTool "Read a file from the workspace. File must be within the workspace root. Respects maxReadBytes limit. Hidden files rejected by default.":
  proc workspaceReadInternal(
    path: string,
    maxBytes: int = 1048576 # 1MB default
  ): Future[string] {.async.} =
    ## Read workspace file with safety constraints
    try:
      let config = WorkspaceConfig(
        root: defaultWorkspaceRoot,
        maxReadBytes: min(maxBytes, 1024 * 1024), # Cap at 1MB
        maxWriteBytes: 1024 * 1024,
        allowOverwrite: false,
        allowHidden: false,
        maxDepth: 3,
        maxFiles: 100
      )

      # Ensure workspace exists
      if not dirExists(config.root):
        createDir(config.root)

      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid:
        return "Error: " & errorMsg

      let fullPath = config.root / path

      if not fileExists(fullPath):
        return "Error: File does not exist: " & path

      let fileSize = getFileSize(fullPath)
      if fileSize > config.maxReadBytes:
        return "Error: File too large (" & $fileSize & " bytes). Max: " &
            $config.maxReadBytes & " bytes."

      let content = readFile(fullPath)
      return content
    except CatchableError as e:
      return "Error reading file: " & e.msg

proc workspaceReadTool*(perms: ToolPermissions = defaultSafePermissions()): Tool =
  result = workspaceReadInternalTool()
  result.name = "workspaceRead"
  result.permissions = perms

llmTool "Write content to a file in the workspace. File must be within the workspace root. Overwrite disabled by default. Respects maxWriteBytes limit.":
  proc workspaceWriteInternal(
    path: string,
    content: string,
    allowOverwrite: bool = false
  ): Future[string] {.async.} =
    ## Write workspace file with safety constraints
    try:
      let config = WorkspaceConfig(
        root: defaultWorkspaceRoot,
        maxReadBytes: 1024 * 1024,
        maxWriteBytes: 1024 * 1024,
        allowOverwrite: allowOverwrite,
        allowHidden: false,
        maxDepth: 3,
        maxFiles: 100
      )

      # Check content size
      if content.len > config.maxWriteBytes:
        return "Error: Content too large (" & $content.len & " bytes). Max: " &
            $config.maxWriteBytes & " bytes."

      # Ensure workspace exists
      if not dirExists(config.root):
        createDir(config.root)

      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid:
        return "Error: " & errorMsg

      let fullPath = config.root / path
      let parent = parentDir(fullPath)

      # Ensure parent directory is within workspace
      if parent != config.root:
        let parentRel = relativePath(parent, config.root)
        let (parentValid, parentError) = validateWorkspacePath(config, parentRel)
        if not parentValid:
          return "Error: Invalid parent directory: " & parentError

      # Check overwrite
      if fileExists(fullPath) and not config.allowOverwrite:
        return "Error: File already exists and overwrite is disabled. Use allowOverwrite=true to replace."

      # Create parent directories if needed
      if not dirExists(parent):
        createDir(parent)

      writeFile(fullPath, content)
      return "Successfully wrote " & $content.len & " bytes to " & path
    except CatchableError as e:
      return "Error writing file: " & e.msg

proc workspaceWriteTool*(perms: ToolPermissions = defaultWritePermissions()): Tool =
  result = workspaceWriteInternalTool()
  result.name = "workspaceWrite"
  result.permissions = perms

llmTool "Modifie un fichier de maniere chirurgicale. Tolere les erreurs d'espacement. Cree un .bak automatique et renvoie le code modifie pour verification. CRITICAL RULE: ALWAYS use this tool for modifying existing code unless the file needs to be entirely rewritten.":
  proc workspacePatchInternal(
    path: string,
    searchContent: string,
    replaceContent: string,
    startLine: int = 1,
    endLine: int = 0,
    allowMultiple: bool = false
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(
        root: defaultWorkspaceRoot,
        maxReadBytes: 1024 * 1024 * 5,
        maxWriteBytes: 1024 * 1024 * 5,
        allowOverwrite: true, allowHidden: false, maxDepth: 3, maxFiles: 100
      )
      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid: return "Error: " & errorMsg
      
      let fullPath = config.root / path
      if not fileExists(fullPath): return "Error: File not found: " & path
      if getFileSize(fullPath) > config.maxReadBytes: return "Error: File too large to patch."
      
      let fileContent = readFile(fullPath)
      let fileLines = fileContent.splitLines()
      var searchLines = searchContent.splitLines()
      let replaceLines = replaceContent.splitLines()
      
      # Ignore leading/trailing empty lines for searching robustness
      while searchLines.len > 0 and searchLines[0].strip() == "": searchLines.delete(0)
      while searchLines.len > 0 and searchLines[^1].strip() == "": searchLines.delete(searchLines.high)
      
      var cleanSearch: seq[string] = @[]
      for s in searchLines: cleanSearch.add(s.strip())
      
      if cleanSearch.len == 0:
        return "Error: searchContent is empty or only whitespace."
        
      let searchStartIdx = max(0, startLine - 1 - 10) # 10 lines tolerance
      let searchEndIdx = if endLine <= 0: fileLines.len - 1 else: min(fileLines.len - 1, endLine - 1 + 10)
      
      var matches: seq[int] = @[]
      for i in searchStartIdx .. searchEndIdx - cleanSearch.len + 1:
        var isMatch = true
        for j in 0 ..< cleanSearch.len:
          if fileLines[i+j].strip() != cleanSearch[j]:
            isMatch = false
            break
        if isMatch: matches.add(i)
        
      if matches.len == 0:
        return "Error: searchContent not found between lines " & $(searchStartIdx+1) & " and " & $(searchEndIdx+1) & "."
      elif matches.len > 1 and not allowMultiple:
        return "Error: searchContent matched " & $matches.len & " times. Narrow your startLine/endLine or set allowMultiple=true."
        
      var baseIndent = ""
      if matches.len > 0:
        let originalLine = fileLines[matches[0]]
        for c in originalLine:
          if c in {' ', '\t'}: baseIndent.add(c)
          else: break
          
      var minIndent = -1
      for rLine in replaceLines:
        if rLine.strip() != "":
          var currentIndent = 0
          for c in rLine:
            if c in {' ', '\t'}: currentIndent += 1
            else: break
          if minIndent == -1 or currentIndent < minIndent:
            minIndent = currentIndent
      if minIndent == -1: minIndent = 0
      
      var processedReplaceLines: seq[string] = @[]
      for rLine in replaceLines:
        if rLine.strip() == "": processedReplaceLines.add("")
        else: processedReplaceLines.add(baseIndent & rLine.substr(minIndent))
        
      var newLines: seq[string] = @[]
      var currMatchIdx = 0
      var i = 0
      var lastMatch = -1
      
      while i < fileLines.len:
        if currMatchIdx < matches.len and i == matches[currMatchIdx]:
          lastMatch = newLines.len # record where we inserted in the new file
          for rLine in processedReplaceLines:
            newLines.add(rLine)
          i += cleanSearch.len
          currMatchIdx += 1
        else:
          newLines.add(fileLines[i])
          i += 1
          
      # Create backup
      copyFile(fullPath, fullPath & ".bak")
      
      # Write new content
      writeFile(fullPath, newLines.join("\n"))
      
      # Visual feedback
      let contextStart = max(0, lastMatch - 3)
      let contextEnd = min(newLines.len - 1, lastMatch + replaceLines.len + 3)
      var feedback = "Success. Backup created at " & path & ".bak\nNew context:\n"
      for idx in contextStart .. contextEnd:
        let prefix = if idx >= lastMatch and idx < lastMatch + replaceLines.len: " + " else: "   "
        feedback &= $(idx+1) & ":" & prefix & newLines[idx] & "\n"
        
      return feedback
    except CatchableError as e:
      return "Error patching file: " & e.msg

proc workspacePatchTool*(perms: ToolPermissions = defaultWritePermissions()): Tool =
  result = workspacePatchInternalTool()
  result.name = "workspacePatch"
  result.permissions = perms


# =============================================================================
# Dangerous Operations (Requires Confirmation)
# =============================================================================

llmTool "Remove a file or directory from the workspace. DANGEROUS: Requires confirmation.":
  proc workspaceRemoveInternal(
    path: string,
    recursive: bool = false
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(
        root: defaultWorkspaceRoot, allowHidden: true, maxDepth: 0, maxFiles: 0, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: false
      )
      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid: return "Error: " & errorMsg
      
      let fullPath = config.root / path
      if not fileExists(fullPath) and not dirExists(fullPath):
        return "Error: Path does not exist: " & path
      
      if dirExists(fullPath):
        if recursive:
          removeDir(fullPath)
          return "Successfully removed directory recursively: " & path
        else:
          var empty = true
          for k, p in walkDir(fullPath): empty = false; break
          if not empty:
            return "Error: Directory not empty. Use recursive=true to force."
          removeDir(fullPath)
          return "Successfully removed empty directory: " & path
      else:
        removeFile(fullPath)
        return "Successfully removed file: " & path
    except CatchableError as e:
      return "Error removing path: " & e.msg

proc workspaceRemoveTool*(perms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation}): Tool =
  result = workspaceRemoveInternalTool()
  result.name = "workspaceRemove"
  result.permissions = perms


llmTool "Move or rename a file or directory within the workspace. DANGEROUS: Requires confirmation.":
  proc workspaceMoveInternal(
    source: string,
    destination: string,
    allowOverwrite: bool = false
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: true, maxDepth: 0, maxFiles: 0, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: false)
      let (vSrc, eSrc) = validateWorkspacePath(config, source)
      if not vSrc: return "Error source: " & eSrc
      let (vDst, eDst) = validateWorkspacePath(config, destination)
      if not vDst: return "Error destination: " & eDst
      
      let fullSrc = config.root / source
      let fullDst = config.root / destination
      
      if not fileExists(fullSrc) and not dirExists(fullSrc):
        return "Error: Source does not exist."
        
      if dirExists(fullDst) or fileExists(fullDst):
        if allowOverwrite:
          if dirExists(fullDst): removeDir(fullDst)
          else: removeFile(fullDst)
        else:
          return "Error: Destination exists and allowOverwrite is false."
      
      let parent = parentDir(fullDst)
      if not dirExists(parent): createDir(parent)
      
      if dirExists(fullSrc):
        moveDir(fullSrc, fullDst)
      else:
        moveFile(fullSrc, fullDst)
      return "Successfully moved " & source & " to " & destination
    except CatchableError as e:
      return "Error moving: " & e.msg

proc workspaceMoveTool*(perms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation, tpWriteOnly}): Tool =
  result = workspaceMoveInternalTool()
  result.name = "workspaceMove"
  result.permissions = perms


llmTool "Copy a file or directory within the workspace. DANGEROUS: Requires confirmation.":
  proc workspaceCopyInternal(
    source: string,
    destination: string,
    allowOverwrite: bool = false
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: true, maxDepth: 0, maxFiles: 0, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: false)
      let (vSrc, eSrc) = validateWorkspacePath(config, source)
      if not vSrc: return "Error source: " & eSrc
      let (vDst, eDst) = validateWorkspacePath(config, destination)
      if not vDst: return "Error destination: " & eDst
      
      let fullSrc = config.root / source
      let fullDst = config.root / destination
      
      if not fileExists(fullSrc) and not dirExists(fullSrc):
        return "Error: Source does not exist."
        
      if dirExists(fullDst) or fileExists(fullDst):
        if allowOverwrite:
          if dirExists(fullDst): removeDir(fullDst)
          else: removeFile(fullDst)
        else:
          return "Error: Destination exists and allowOverwrite is false."
          
      let parent = parentDir(fullDst)
      if not dirExists(parent): createDir(parent)
          
      if dirExists(fullSrc):
        copyDir(fullSrc, fullDst)
      else:
        copyFile(fullSrc, fullDst)
      return "Successfully copied " & source & " to " & destination
    except CatchableError as e:
      return "Error copying: " & e.msg

proc workspaceCopyTool*(perms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation, tpWriteOnly}): Tool =
  result = workspaceCopyInternalTool()
  result.name = "workspaceCopy"
  result.permissions = perms


llmTool "Change file permissions (chmod) within the workspace. DANGEROUS: Requires confirmation.":
  proc workspaceChmodInternal(
    path: string,
    permissions: int
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: true, maxDepth: 0, maxFiles: 0, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: false)
      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid: return "Error: " & errorMsg
      
      let fullPath = config.root / path
      if not fileExists(fullPath) and not dirExists(fullPath):
        return "Error: Path does not exist: " & path
        
      var perms: set[FilePermission] = {}
      if (permissions and 0o400) != 0: perms.incl(fpUserRead)
      if (permissions and 0o200) != 0: perms.incl(fpUserWrite)
      if (permissions and 0o100) != 0: perms.incl(fpUserExec)
      if (permissions and 0o040) != 0: perms.incl(fpGroupRead)
      if (permissions and 0o020) != 0: perms.incl(fpGroupWrite)
      if (permissions and 0o010) != 0: perms.incl(fpGroupExec)
      if (permissions and 0o004) != 0: perms.incl(fpOthersRead)
      if (permissions and 0o002) != 0: perms.incl(fpOthersWrite)
      if (permissions and 0o001) != 0: perms.incl(fpOthersExec)
      
      setFilePermissions(fullPath, perms)
      return "Successfully changed permissions of " & path
    except CatchableError as e:
      return "Error changing permissions: " & e.msg

proc workspaceChmodTool*(perms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation, tpWriteOnly}): Tool =
  result = workspaceChmodInternalTool()
  result.name = "workspaceChmod"
  result.permissions = perms

# =============================================================================
# Native Shell-like Operations (Grep, Find, Append)
# =============================================================================

llmTool "Search for a text pattern inside a specific file in the workspace (like grep). Safe and requires no confirmation.":
  proc workspaceGrepInternal(
    path: string,
    pattern: string,
    caseInsensitive: bool = false,
    maxLines: int = 100
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: false, maxDepth: 0, maxFiles: 0, maxReadBytes: 1024 * 1024 * 5, maxWriteBytes: 0, allowOverwrite: false)
      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid: return "Error: " & errorMsg
      
      let fullPath = config.root / path
      if not fileExists(fullPath): return "Error: File does not exist."
      
      if getFileSize(fullPath) > config.maxReadBytes:
        return "Error: File too large to grep (Max 5MB)."
        
      var matches = newJArray()
      var lineNum = 1
      let searchPattern = if caseInsensitive: pattern.toLowerAscii() else: pattern
      
      for line in lines(fullPath):
        let searchLine = if caseInsensitive: line.toLowerAscii() else: line
        if searchPattern in searchLine:
          matches.add(%*{"line": lineNum, "content": line.strip()})
          if matches.len >= maxLines:
            matches.add(%*{"line": -1, "content": "... (Truncated to " & $maxLines & " results)"})
            break
        lineNum += 1
        
      return $ %*{"file": path, "matches": matches}
    except CatchableError as e:
      return "Error searching file: " & e.msg

proc workspaceGrepTool*(perms: ToolPermissions = defaultSafePermissions()): Tool =
  result = workspaceGrepInternalTool()
  result.name = "workspaceGrep"
  result.permissions = perms


llmTool "Search for files and directories matching a pattern in the workspace (like find). Safe and requires no confirmation.":
  proc workspaceFindInternal(
    pattern: string,
    path: string = "."
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: false, maxDepth: 5, maxFiles: 500, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: false)
      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid: return "Error: " & errorMsg
      
      let startPath = config.root / path
      if not dirExists(startPath): return "Error: Directory does not exist."
      
      var matches = newJArray()
      var count = 0
      
      let searchPattern = pattern.toLowerAscii()
      
      for p in walkDirRec(startPath):
        if count >= config.maxFiles:
          matches.add(%*{"path": "... (Truncated)"})
          break
          
        let relPath = relativePath(p, config.root)
        let name = extractFilename(p)
        
        if not config.allowHidden and name.len > 0 and name[0] == '.':
          continue
          
        if searchPattern in name.toLowerAscii() or searchPattern in relPath.toLowerAscii():
          matches.add(%*{"path": relPath})
          count += 1
          
      return $ %*{"matches": matches}
    except CatchableError as e:
      return "Error finding files: " & e.msg

proc workspaceFindTool*(perms: ToolPermissions = defaultSafePermissions()): Tool =
  result = workspaceFindInternalTool()
  result.name = "workspaceFind"
  result.permissions = perms


llmTool "Append content to a file in the workspace (like shell >>). File must be within the workspace root.":
  proc workspaceAppendInternal(
    path: string,
    content: string
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, maxReadBytes: 0, maxWriteBytes: 1024*1024, allowOverwrite: true, allowHidden: false, maxDepth: 0, maxFiles: 0)
      
      if content.len > config.maxWriteBytes:
        return "Error: Content too large."

      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid: return "Error: " & errorMsg

      let fullPath = config.root / path
      let parent = parentDir(fullPath)
      
      if not dirExists(parent): createDir(parent)

      var f: File
      if open(f, fullPath, fmAppend):
        f.write(content)
        f.close()
        return "Successfully appended " & $content.len & " bytes to " & path
      else:
        return "Error: Could not open file for appending."
    except CatchableError as e:
      return "Error appending file: " & e.msg

proc workspaceAppendTool*(perms: ToolPermissions = defaultWritePermissions()): Tool =
  result = workspaceAppendInternalTool()
  result.name = "workspaceAppend"
  result.permissions = perms


llmTool "Download a file from a URL directly to the workspace. Keeps large files out of the LLM context. DANGEROUS: Requires confirmation.":
  proc workspaceDownloadInternal(
    url: string,
    destination: string
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: true, allowHidden: false, maxDepth: 0, maxFiles: 0)
      let (isValid, errorMsg) = validateWorkspacePath(config, destination)
      if not isValid: return "Error: " & errorMsg
      
      let fullDst = config.root / destination
      let parent = parentDir(fullDst)
      if not dirExists(parent): createDir(parent)
      
      var client = newHttpClient()
      client.downloadFile(url, fullDst)
      client.close()
      
      return "Successfully downloaded URL to " & destination
    except CatchableError as e:
      return "Error downloading file: " & e.msg

proc workspaceDownloadTool*(perms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation, tpWriteOnly}): Tool =
  result = workspaceDownloadInternalTool()
  result.name = "workspaceDownload"
  result.permissions = perms


llmTool "Read specific lines from a large file in the workspace (Pagination). Use this to read large files piece by piece without overflowing context. Safe.":
  proc workspaceReadLinesInternal(
    path: string,
    startLine: int,
    maxLines: int = 200
  ): Future[string] {.async.} =
    try:
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: false, maxDepth: 0, maxFiles: 0, maxReadBytes: 1024 * 1024 * 50, maxWriteBytes: 0, allowOverwrite: false)
      let (isValid, errorMsg) = validateWorkspacePath(config, path)
      if not isValid: return "Error: " & errorMsg
      
      let fullPath = config.root / path
      if not fileExists(fullPath): return "Error: File does not exist."
      
      if getFileSize(fullPath) > config.maxReadBytes:
        return "Error: File too large (Max 50MB)."
        
      var content = ""
      var currentLine = 1
      var linesRead = 0
      
      for line in lines(fullPath):
        if currentLine >= startLine:
          content &= line & "\n"
          linesRead += 1
          if linesRead >= maxLines:
            content &= "\n... (Truncated. Use startLine=" & $(currentLine + 1) & " to read more)"
            break
        currentLine += 1
        
      if content == "":
        return "EOF Reached or startLine is past the end of the file."
        
      return content
    except CatchableError as e:
      return "Error reading lines: " & e.msg

proc workspaceReadLinesTool*(perms: ToolPermissions = defaultSafePermissions()): Tool =
  result = workspaceReadLinesInternalTool()
  result.name = "workspaceReadLines"
  result.permissions = perms

# =============================================================================
# Helper function
# =============================================================================

proc registerAllWorkspaceTools*(
  registry: ToolRegistry,
  safePerms: ToolPermissions = defaultSafePermissions(),
  writePerms: ToolPermissions = defaultWritePermissions(),
  dangerousPerms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation}
) =
  ## Convenience helper to register all available workspace tools at once.
  registry.register(workspaceListTool(safePerms))
  registry.register(workspaceReadTool(safePerms))
  registry.register(workspaceWriteTool(writePerms))
  registry.register(workspacePatchTool(writePerms))
  registry.register(workspaceAppendTool(writePerms))
  registry.register(workspaceGrepTool(safePerms))
  registry.register(workspaceFindTool(safePerms))
  registry.register(workspaceReadLinesTool(safePerms))
  registry.register(workspaceDownloadTool(dangerousPerms + {tpWriteOnly}))
  registry.register(workspaceRemoveTool(dangerousPerms))
  registry.register(workspaceMoveTool(dangerousPerms + {tpWriteOnly}))
  registry.register(workspaceCopyTool(dangerousPerms + {tpWriteOnly}))
  registry.register(workspaceChmodTool(dangerousPerms + {tpWriteOnly}))