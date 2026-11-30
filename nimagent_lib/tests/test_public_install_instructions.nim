# ==============================================================================
# NimAgent - Public Install Instructions Verification
# ==============================================================================

import std/[unittest, os, strutils]

suite "Public Install Instructions Verification":

  test "PUBLIC_INSTALL_ACCEPTANCE.md contains correct commands":
    let path = "docs" / "release" / "PUBLIC_INSTALL_ACCEPTANCE.md"
    check fileExists(path)
    
    let content = readFile(path)
    
    # Check that it contains the correct tag and repo installation command
    check "nimble install -y \"https://github.com/Tr1umV1RAT/nimagent_lib@#v0.1.0-beta.1\"" in content
    check "import nimagent" in content
    check "newNimAgentClient" in content

  test "GETTING_STARTED.md contains correct git clone command":
    let path = "docs" / "GETTING_STARTED.md"
    check fileExists(path)
    
    let content = readFile(path)
    check "git clone https://github.com/Tr1umV1RAT/nimagent_lib.git" in content
