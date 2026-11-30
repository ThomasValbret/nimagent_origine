import std/[unittest, os, strutils]

suite "Public API - Examples Import Invariants":
  test "examples 01 to 09 must not import internal code directly":
    let examplesDir = getCurrentDir() / "examples"
    check dirExists(examplesDir)
    
    for kind, path in walkDir(examplesDir):
      if kind == pcFile and path.endsWith(".nim") and path.splitPath().tail.startsWith("ex0"):
        let contents = readFile(path)
        
        # Check that we do not import subfolders under src/ directly
        let forbiddenImports = [
          "src/assistant",
          "src/providers/",
          "src/memory/",
          "src/contextual_safety_runtime",
          "src/gateway",
          "src/crypto",
          "src/utils",
          "../src"
        ]
        
        for forbidden in forbiddenImports:
          check not contents.contains(forbidden)
