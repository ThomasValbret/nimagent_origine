# ==============================================================================
# NimAgent - Clean Install Package Tests
# ==============================================================================

import std/[unittest, os, strutils]

suite "Package Cleanliness and Configuration Invariants":

  test "Source directory must not contain backups, quarantines, or local state":
    let srcDir = "src"
    check dirExists(srcDir)
    
    var badFiles: seq[string] = @[]
    for file in walkDirRec(srcDir):
      let pathLower = file.toLowerAscii()
      
      # Check for common backup, quarantine or development state leftovers
      if ("backup" in pathLower and "backup_store.nim" notin pathLower) or "quarantine" in pathLower:
        badFiles.add(file)
      if ".pi" in pathLower or ".nimagent" in pathLower or ".remember" in pathLower:
        badFiles.add(file)
      if "_memory.json" in pathLower or "harness_weights.json" in pathLower:
        badFiles.add(file)
      if "~" in pathLower or ".swp" in pathLower or ".swo" in pathLower:
        badFiles.add(file)
        
    check badFiles.len == 0

  test "Package manifest nimagent.nimble must be valid and clean":
    let manifestPath = "nimagent.nimble"
    check fileExists(manifestPath)
    
    let content = readFile(manifestPath)
    
    # Verify core metadata is present
    check "version" in content
    check "license" in content
    check "MIT" in content
    check "srcDir" in content
    check "\"src\"" in content or "'src'" in content
    
    # Verify required dependencies are declared
    check "requires \"db_connector" in content
    check "requires \"nimcrypto" in content
    check "requires \"nim_kyber" in content
    check "requires \"checksums" in content
    
    # Verify no references to obsolete directories like cli/
    check "cli/" notin content
    check "agent_cli" notin content
