# ==============================================================================
# NimAgent - Installed Package Audit Validation
# ==============================================================================

import std/[unittest, os, osproc, strutils]

suite "Installed Package Structure and Hygiene Validation":

  test "Installed global nimble package contains facade files and prompt resources without dev files":
    # 1. Resolve path of globally installed nimagent package
    let (pathOutput, exitCode) = execCmdEx("nimble path nimagent")
    
    if exitCode != 0:
      checkpoint("Nimble package 'nimagent' is not installed globally. Run nimble install first.")
    else:
      let pkgPaths = pathOutput.strip().splitLines()
      check pkgPaths.len > 0 and pkgPaths[0].strip().len > 0
      if pkgPaths.len > 0 and pkgPaths[0].strip().len > 0:
        let pkgPath = pkgPaths[0].strip()
        check dirExists(pkgPath)
        
        # 2. Check for presence of core facade files and prompts (flattened by srcDir = "src")
        check fileExists(pkgPath / "nimagent.nim")
        check fileExists(pkgPath / "nimagent/public_api.nim")
        check fileExists(pkgPath / "nimagent/public_types.nim")
        check fileExists(pkgPath / "nimagent/public_errors.nim")
        check fileExists(pkgPath / "prompts/roles/coder.md")
        check fileExists(pkgPath / "prompts/roles/reviewer.md")
        
        # 3. Check for absolute absence of quarantined, local state, or dev notebook files
        var forbiddenFound: seq[string] = @[]
        for file in walkDirRec(pkgPath):
          let fileLower = file.toLowerAscii()
          
          # Dev notebooks and checkpoints
          if "lab_notebook.md" in fileLower or "walkthrough.md" in fileLower or "task.md" in fileLower:
            forbiddenFound.add(file)
            
          # Backups and quarantines
          if "backups" in fileLower or "quarantine" in fileLower:
            # Exclude valid code file backup_store.nim
            if "backup_store.nim" notin fileLower:
              forbiddenFound.add(file)
              
          # Caches and DBs
          if ".pi" in fileLower or ".nimagent" in fileLower or ".remember" in fileLower or "nimcache" in fileLower:
            forbiddenFound.add(file)
            
        check forbiddenFound.len == 0
