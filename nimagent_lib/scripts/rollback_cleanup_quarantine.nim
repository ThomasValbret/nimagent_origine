import std/[os, json, strutils]

proc rollback*(manifestPath: string) =
  ## Reads a manifest.json produced by apply_cleanup_quarantine.nim
  ## and moves every file back to its original location.
  let manifestStr = readFile(manifestPath)
  let manifest = parseJson(manifestStr)
  if manifest.kind != JObject:
    quit "Invalid manifest format"
  let moved = manifest["moved"]
  if moved.kind != JArray:
    quit "Invalid manifest format"
  for entry in moved:
    let src = entry["to"].getStr()
    var dst = entry["from"].getStr()
    if not isAbsolute(dst):
      let rootDir = manifestPath.absolutePath.parentDir.parentDir.parentDir.parentDir
      dst = rootDir / dst
    # Ensure destination directory exists
    createDir(parentDir(dst))
    if fileExists(src):
      moveFile(src, dst)
    elif dirExists(src):
      moveDir(src, dst)
    else:
      echo "Warning: entry not found in quarantine: ", src
  echo "Rollback completed."

when isMainModule:
  if paramCount() != 1:
    quit "Usage: rollback_cleanup_quarantine.nim <manifestPath>"
  rollback(paramStr(1))
