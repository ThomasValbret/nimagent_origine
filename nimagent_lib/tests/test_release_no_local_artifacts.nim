# ==============================================================================
# NimAgent - No Local Artifacts Validation
# ==============================================================================

import std/[unittest, os, strutils]

suite "Source Tree Cleanliness and No Local Artifacts Validation":

  test "Source and tests directories must not contain compiled binaries or memory logs":
    let root = getCurrentDir()
    check dirExists(root / "src")
    check dirExists(root / "tests")
    
    var badFiles: seq[string] = @[]
    
    # Check src/ and tests/
    for folder in ["src", "tests"]:
      for file in walkDirRec(root / folder):
        let pathLower = file.toLowerAscii()
        
        # 1. No temporary memory dumps
        if "_memory.json" in pathLower:
          badFiles.add(file)
          
        # 2. No compiled binary files (no extension, executable, and not a directory)
        # Note: Nim compiled binaries on Linux have no extension and are executable.
        let (dir, name, ext) = splitFile(file)
        if ext.len == 0 and fileExists(file):
          # Skip common system or script files if any, but under src/ and tests/ there should be no extension-less files except directories.
          # On Unix, check if the file has execute permission
          let permissions = getFileInfo(file).permissions
          if fpUserExec in permissions:
            # Ignore transient test binaries generated in tests/ during nimble test execution
            if folder == "tests" and name.startsWith("test_"):
              discard
            else:
              badFiles.add(file)
            
    checkpoint("Bad files found:\n" & badFiles.join("\n"))
    check badFiles.len == 0
