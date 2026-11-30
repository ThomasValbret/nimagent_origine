# ==============================================================================
# NimAgent - Public Doc Links and Security Invariant Verification
# ==============================================================================

import std/[unittest, os, strutils]

suite "Public Doc Links and Security Invariants":

  test "Verify README.md has no links to private/local artifacts":
    let readme = "README.md"
    check fileExists(readme)
    let content = readFile(readme)
    
    check "lab_notebook.md" notin content
    check "task.md" notin content
    check "walkthrough.md" notin content

  test "Verify public docs contain no references to OffensiveNode features":
    # List of files in public docs
    let docFiles = @[
      "README.md",
      "docs/GETTING_STARTED.md",
      "docs/PUBLIC_API.md",
      "docs/ARCHITECTURE.md",
      "docs/SAFETY_MODEL.md",
      "docs/USER_GUIDE.md",
      "docs/EXAMPLES.md",
      "docs/API_OVERVIEW.md",
      "docs/PROVIDERS.md",
      "docs/PROJECT_WORKSPACE.md",
      "docs/BACKGROUND_JOBS.md",
      "docs/CONTRIBUTING.md"
    ]
    
    let forbiddenWords = @[
      "offensivenode", "nimred", "redcore", "redworkers", 
      "implant", "offensive runtime", "red team workers"
    ]
    
    for f in docFiles:
      if fileExists(f):
        let content = readFile(f).toLowerAscii()
        for word in forbiddenWords:
          if word in content:
            checkpoint("Forbidden word '" & word & "' found in: " & f)
            fail()

  test "Verify OffensiveNode reference in ROADMAP or SECURITY is general only":
    let allowedDocs = @["docs/ROADMAP.md", "docs/SECURITY.md", "docs/roadmap.md"]
    let expectedPhrase = "Future authorized lab / arena integrations may live in separate private or downstream packages."
    
    for f in allowedDocs:
      if fileExists(f):
        let content = readFile(f)
        if "OffensiveNode" in content:
          # Verify the mention matches the authorized general disclaimer format
          check expectedPhrase in content
