import unittest
import std/[os, strutils]

suite "Docs Publication Links":
  setup:
    let rootDir = getCurrentDir()
  
  test "README and key docs exist":
    let requiredDocs = @[
      "README.md",
      "docs/GETTING_STARTED.md",
      "docs/ARCHITECTURE.md",
      "docs/SAFETY_MODEL.md",
      "docs/USER_GUIDE.md",
      "docs/EXAMPLES.md",
      "docs/API_OVERVIEW.md",
      "docs/PROVIDERS.md",
      "docs/PROJECT_WORKSPACE.md",
      "docs/BACKGROUND_JOBS.md",
      "docs/ROADMAP.md",
      "docs/CONTRIBUTING.md",
      "docs/SECURITY.md"
    ]
    for doc in requiredDocs:
      check fileExists(rootDir / doc)
      
  test "No links to old src/examples paths":
    let requiredDocs = @[
      "README.md",
      "docs/GETTING_STARTED.md",
      "docs/ARCHITECTURE.md",
      "docs/SAFETY_MODEL.md",
      "docs/USER_GUIDE.md",
      "docs/EXAMPLES.md",
      "docs/API_OVERVIEW.md",
      "docs/PROVIDERS.md",
      "docs/PROJECT_WORKSPACE.md",
      "docs/BACKGROUND_JOBS.md",
      "docs/ROADMAP.md",
      "docs/CONTRIBUTING.md",
      "docs/SECURITY.md"
    ]
    for doc in requiredDocs:
      if fileExists(rootDir / doc):
        let content = readFile(rootDir / doc)
        if "src/examples" in content:
          echo "Found obsolete src/examples link in: ", doc
          check false
    check true
