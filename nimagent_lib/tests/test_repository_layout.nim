# ==============================================================================
# NimAgent - Repository Layout Verification
# ==============================================================================

import std/[unittest, os, osproc, strutils]

suite "Repository Layout Verification":

  test "Verify expected directories and files exist":
    let expectedFiles = @[
      "README.md",
      "CHANGELOG.md",
      "LICENSE",
      "CODE_OF_CONDUCT.md",
      "nimagent.nimble",
      "src/nimagent.nim",
      "src/nimagent/public_api.nim",
      "src/nimagent/public_types.nim",
      "src/nimagent/public_errors.nim",
      "docs/release/REPOSITORY_LAYOUT.md",
      "docs/release/PUBLICATION_FILE_POLICY.md",
      "docs/release/LEGACY_AND_EXPERIMENTAL_MODULES.md",
      "docs/release/NIMBLE_PACKAGE_LAYOUT.md"
    ]
    
    for f in expectedFiles:
      check fileExists(f)

  test "Verify no forbidden development artifacts are tracked by Git":
    let (output, exitCode) = execCmdEx("git ls-files")
    check exitCode == 0
    
    let trackedFiles = output.splitLines()
    for f in trackedFiles:
      let path = f.toLowerAscii()
      
      # Prohibited folders/files
      check "release-bundle/" notin path
      check ".quarantine/" notin path
      check "backups/" notin path
      check ".nimagent/" notin path
      check ".remember/" notin path
      
      # Ends of paths to be careful
      let isProhibitedSuffix = path.endsWith(".tar.gz")
      check not isProhibitedSuffix

