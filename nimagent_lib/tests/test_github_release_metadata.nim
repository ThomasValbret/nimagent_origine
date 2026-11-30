# ==============================================================================
# NimAgent - GitHub Release Metadata Verification
# ==============================================================================

import std/[unittest, os, strutils]

suite "GitHub Release Metadata Verification":

  test "nimagent.nimble checks":
    let nimbleContent = readFile("nimagent.nimble")
    
    # Check for essential metadata fields
    check "version" in nimbleContent
    check "author" in nimbleContent
    check "description" in nimbleContent
    check "license" in nimbleContent
    check "srcDir" in nimbleContent
    check "requires" in nimbleContent
    check "installExt" in nimbleContent
    
    # Confirm name of the file is nimagent.nimble (which defines the package name 'nimagent')
    check fileExists("nimagent.nimble")

  test "README.md license and beta status checks":
    let readmeContent = readFile("README.md")
    
    # 1. License MIT is mentioned
    check "MIT" in readmeContent
    
    # 2. Maturity status contains BETA and is placed before Quickstart
    let betaIdx = readmeContent.find("Current Maturity Status")
    let quickstartIdx = readmeContent.find("Quickstart")
    
    check betaIdx != -1
    check quickstartIdx != -1
    check betaIdx < quickstartIdx

  test "No private/temp repository URLs in codebase":
    let filesToCheck = @[
      "README.md",
      "nimagent.nimble",
      ".github/workflows/ci.yml",
      ".github/workflows/release-check.yml"
    ]
    
    for f in filesToCheck:
      if fileExists(f):
        let content = readFile(f)
        let lines = content.splitLines()
        for line in lines:
          let lowerLine = line.toLowerAscii()
          if "github.com" in lowerLine or "git@" in lowerLine:
            check "tr1umv1rat/nimagent_lib" in lowerLine
            check "temp" notin lowerLine
            check "private" notin lowerLine

