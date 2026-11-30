import std/[os, strutils, options]
import ./patch_types
import ./patch_sandbox
import ../../core/security

proc applyPatchToSandbox*(
  proposal: PatchProposal,
  review: PatchReviewResult,
  sandbox: PatchSandbox
): SandboxPatchApplyResult =
  if review.decision != prdAcceptForProposal:
    raise newException(ValueError, "Cannot apply patch: review decision is not prdAcceptForProposal.")
    
  var res = SandboxPatchApplyResult(status: spasFailed, changedPaths: @[], sandboxId: sandbox.id)
  
  for hunk in proposal.hunks:
    let gv = initGenericValidator()
    if gv.isForbiddenPath(hunk.targetPath) or containsPathTraversal(hunk.targetPath):
      raise newException(ValueError, "Path rejected by security validator: " & hunk.targetPath)
      
    if hunk.targetPath.isAbsolute():
      raise newException(ValueError, "Absolute paths are not allowed: " & hunk.targetPath)
      
    let finalPath = sandbox.sandboxPath / hunk.targetPath
    let normFinal = normalizedPath(finalPath)
    let normSandbox = normalizedPath(sandbox.sandboxPath)
    
    if normFinal != normSandbox and not normFinal.startsWith(normSandbox & DirSep):
      raise newException(ValueError, "Path traversal attempt escaping sandbox: " & normFinal)
      
    var lines: seq[string] = @[]
    if fileExists(normFinal):
      lines = readFile(normFinal).splitLines()
      
    let zeroOldStart = max(0, hunk.oldStart - 1)
    let zeroOldEnd = max(0, hunk.oldEnd - 1)
    
    if lines.len > 0 and (zeroOldStart > lines.len or zeroOldEnd >= lines.len):
      raise newException(ValueError, "Hunk bounds out of range for " & hunk.targetPath)
      
    var actualOld = ""
    if lines.len > 0 and zeroOldStart < lines.len and zeroOldEnd < lines.len:
      var oldLines: seq[string] = @[]
      for i in zeroOldStart..zeroOldEnd:
        oldLines.add(lines[i])
      actualOld = oldLines.join("\n")
      
    if hunk.oldContent != "" and actualOld.strip() != hunk.oldContent.strip():
      raise newException(ValueError, "oldContent mismatch in " & hunk.targetPath & "\nExpected:\n" & hunk.oldContent & "\nActual:\n" & actualOld)
      
    var newLines: seq[string] = @[]
    for i in 0 ..< zeroOldStart:
      newLines.add(lines[i])
      
    if hunk.newContent != "":
      let newBlockLines = hunk.newContent.splitLines()
      for line in newBlockLines:
        newLines.add(line)
        
    if lines.len > 0:
      for i in zeroOldEnd + 1 ..< lines.len:
        newLines.add(lines[i])
        
    let newFullContent = newLines.join("\n")
    
    let tempFile = normFinal & ".tmp"
    writeFile(tempFile, newFullContent)
    moveFile(tempFile, normFinal)
    
    if hunk.targetPath notin res.changedPaths:
      res.changedPaths.add(hunk.targetPath)
      
  res.status = spasApplied
  return res
