# ==============================================================================
# NimAgent - Legacy and Experimental Modules Documentation Verification
# ==============================================================================

import std/[unittest, os, strutils]

suite "Legacy and Experimental Modules Documentation Verification":

  test "Verify LEGACY_AND_EXPERIMENTAL_MODULES.md documents all ambiguous modules":
    let path = "docs" / "release" / "LEGACY_AND_EXPERIMENTAL_MODULES.md"
    check fileExists(path)
    
    let content = readFile(path)
    
    let ambiguousModules = @[
      "src/cognitive_harness/",
      "src/companion/",
      "src/web/site/semantic-pointer/",
      "src/workspace/"
    ]
    
    for md in ambiguousModules:
      check md in content
