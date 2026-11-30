import std/[os, strutils, times, json, sequtils]
import repo_publication_audit

type
  ManifestEntry = object
    `from`: string
    to: string
    reason: string

  Manifest = object
    createdAt: string
    moved: seq[ManifestEntry]

proc applyQuarantine*(rootDir: string, dryRun: bool = false): string =
  let timestamp = now().format("yyyyMMdd'T'HHmmss")
  let quarantineDir = rootDir / ".quarantine" / "publication_cleanup" / timestamp
  
  if not dryRun:
    createDir(quarantineDir)
  
  let entries = runAudit(rootDir)
  var manifest = Manifest(createdAt: timestamp, moved: @[])
  
  var deletedCount = 0
  var movedCount = 0
  
  for e in entries:
    if e.recommendation == actDeleteCandidate:
      let targetPath = quarantineDir / e.path
      if not dryRun:
        createDir(parentDir(targetPath))
        try:
          moveFile(rootDir / e.path, targetPath)
        except OSError:
          try: moveDir(rootDir / e.path, targetPath) except: discard
      
      manifest.moved.add(ManifestEntry(`from`: e.path, to: targetPath, reason: e.reasons.join(", ")))
      deletedCount += 1
      
    elif e.recommendation == actMove and e.path.startswith("src/examples/"):
      let fileName = e.path.splitFile().name & e.path.splitFile().ext
      if e.path.endswith(".nim"):
        let targetPath = rootDir / "examples" / fileName
        if not dryRun:
          createDir(parentDir(targetPath))
          moveFile(rootDir / e.path, targetPath)
        manifest.moved.add(ManifestEntry(`from`: e.path, to: targetPath, reason: "Moved valid example source"))
        movedCount += 1
      else:
        # It's an example binary, move to quarantine
        let targetPath = quarantineDir / "examples_binaries" / fileName
        if not dryRun:
          createDir(parentDir(targetPath))
          try:
            moveFile(rootDir / e.path, targetPath)
          except OSError:
            try: moveDir(rootDir / e.path, targetPath) except: discard
        manifest.moved.add(ManifestEntry(`from`: e.path, to: targetPath, reason: "Moved example binary to quarantine"))
        deletedCount += 1
        
  if not dryRun:
    let manifestStr = %manifest
    writeFile(quarantineDir / "manifest.json", $manifestStr)
    
  echo "Quarantine Apply Complete:"
  echo "  - Quarantined items: ", deletedCount
  echo "  - Moved examples: ", movedCount
  echo "  - Manifest: ", quarantineDir / "manifest.json"
  
  return quarantineDir / "manifest.json"

when isMainModule:
  discard applyQuarantine(getCurrentDir())
