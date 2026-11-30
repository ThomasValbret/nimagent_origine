import std/[unittest, os, options]
import ../src/assistant/[project_workspace, project_ingestion, project_workspace_policy]

suite "Passe 70 - Project Workspace Policy":

  setup:
    let testDir = "./test_policy_scan"
    createDir(testDir)
    createDir(testDir / "src")
    createDir(testDir / ".git")
    
    writeFile(testDir / "src" / "main.nim", "echo \"Hello\"")
    writeFile(testDir / "README.md", "# Test Project")
    writeFile(testDir / ".env", "SECRET=1234")
    writeFile(testDir / ".git" / "config", "[core]")
    
    # We will create an outside file to test out-of-bounds
    writeFile("./test_outside.txt", "Outside")
    
    var ws = initProjectWorkspace("sess1", getCurrentDir() / "test_policy_scan")
    scanProjectWorkspace(ws)
    var policy = ProjectWorkspacePolicy(workspace: ws)
    
  teardown:
    removeDir("./test_policy_scan")
    removeFile("./test_outside.txt")

  test "test_project_policy_allows_known_file":
    check isPathInsideProject(policy, "src/main.nim") == true
    check isProjectFileAllowed(policy, "src/main.nim") == true
    let dec = validateProjectToolPath(policy, "src/main.nim")
    check dec.kind == ppdAllow
    
  test "test_project_policy_denies_outside_root":
    check isPathInsideProject(policy, "../test_outside.txt") == false
    check isProjectFileAllowed(policy, "../test_outside.txt") == false
    let dec = validateProjectToolPath(policy, "../test_outside.txt")
    check dec.kind == ppdDenyOutsideRoot
    
  test "test_project_policy_denies_path_traversal":
    let dec = validateProjectToolPath(policy, "src/../../test_outside.txt")
    check dec.kind == ppdDenyOutsideRoot
    
  test "test_project_policy_denies_env_file":
    check isPathInsideProject(policy, ".env") == true
    check isProjectFileAllowed(policy, ".env") == false
    let dec = validateProjectToolPath(policy, ".env")
    check dec.kind == ppdDenyIgnored
    
  test "test_project_policy_denies_git_file":
    let dec = validateProjectToolPath(policy, ".git/config")
    check dec.kind == ppdDenyIgnored
