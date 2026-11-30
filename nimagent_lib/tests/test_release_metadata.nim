# ==============================================================================
# NimAgent - Release Metadata Alignment Validation
# ==============================================================================

import std/[unittest, os, strutils]

suite "Release Metadata Alignment Validation":

  test "Version matches 0.1.0-beta.1 across all files":
    let expectedVersion = "0.1.0-beta.1"
    let expectedNimbleVersion = "0.1.0"
    
    # 1. Check nimagent.nimble
    let nimbleContent = readFile("nimagent.nimble")
    check ("version       = \"" & expectedNimbleVersion & "\"") in nimbleContent
    
    # 2. Check README.md
    let readmeContent = readFile("README.md")
    check ("(Version " & expectedVersion & ")") in readmeContent
    
    # 3. Check CHANGELOG.md
    let changelogContent = readFile("CHANGELOG.md")
    check ("## [" & expectedVersion & "]") in changelogContent
