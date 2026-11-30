import std/[unittest, os, strutils]

suite "Public API - Safety Surface static invariants":
  test "no forbidden procedures are exported from the facade":
    let publicApiFile = getCurrentDir() / "src/nimagent/public_api.nim"
    check fileExists(publicApiFile)
    
    let contents = readFile(publicApiFile)
    
    # We check that procedures with dangerous names are not exported.
    let forbiddenWords = [
      "promotePatch",
      "finalizePromotion",
      "runCommand",
      "shell",
      "autoApprove",
      "allowPromotion"
    ]
    
    for word in forbiddenWords:
      # If the word is present, make sure it is not exported as a public proc.
      # e.g., "proc word*" or "template word*"
      let procPattern = "proc " & word & "*"
      let templatePattern = "template " & word & "*"
      let funcPattern = "func " & word & "*"
      
      check not contents.contains(procPattern)
      check not contents.contains(templatePattern)
      check not contents.contains(funcPattern)
