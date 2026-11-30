# ==============================================================================
# NimAgent - CI Contract Verification
# ==============================================================================

import std/[unittest, os, strutils]

suite "CI Contract Verification":

  test "Verify ci.yml contract":
    let ciPath = ".github" / "workflows" / "ci.yml"
    check fileExists(ciPath)
    
    let content = readFile(ciPath)
    
    # 1. Verify it defines jobs and matrix on ubuntu-latest and windows-latest
    check "ubuntu-latest" in content
    check "windows-latest" in content
    check "matrix:" in content
    
    # 2. Verify nimble commands are run
    check "nimble check" in content
    check "nimble test" in content
    
    # 3. Verify all 9 examples are compiled
    for i in 1..9:
      let exName = "ex0" & $i
      check exName in content
      
    # 4. Verify clean clone acceptance is run
    check "clean_clone_acceptance.sh" in content

  test "Verify release-check.yml contract":
    let rcPath = ".github" / "workflows" / "release-check.yml"
    check fileExists(rcPath)
    
    let content = readFile(rcPath)
    
    # 1. Verify triggers on v* tags
    check "v*" in content
    check "tags:" in content
    
    # 2. Verify it runs build and verify release candidate scripts
    check "build_release_candidate.sh" in content
    check "verify_release_archive.sh" in content
