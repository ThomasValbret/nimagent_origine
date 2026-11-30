# ==============================================================================
# NimAgent - Nimble Package Layout Verification
# ==============================================================================

import std/[unittest, os, strutils]

suite "Nimble Package Layout Verification":

  test "Verify nimble manifest properties":
    let nimbleFile = "nimagent.nimble"
    check fileExists(nimbleFile)
    
    let content = readFile(nimbleFile)
    
    check "version" in content
    check "author" in content
    check "description" in content
    check "license" in content
    check "srcDir" in content
    check "installExt" in content
    
    # Verify installExt has both nim and md
    check "nim" in content
    check "md" in content

  test "Verify necessary prompt files exist in src":
    let expectedPrompts = @[
      "src/prompts/roles/coder.md",
      "src/prompts/roles/debugger.md",
      "src/prompts/roles/reviewer.md",
      "src/prompts/roles/researcher.md",
      "src/prompts/roles/architect.md",
      "src/prompts/roles/gatekeeper.md"
    ]
    
    for prompt in expectedPrompts:
      check fileExists(prompt)
