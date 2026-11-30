import unittest
import std/[os, strutils]
import ../src/contextual_safety_runtime/patch/patch_sandbox

suite "Patch Sandbox (Passe 11)":
  setup:
    let testWorkspace = getTempDir() / "nimagent_test_workspace"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)
    createDir(testWorkspace)
    writeFile(testWorkspace / "main.nim", "echo \"hello\"")
    createDir(testWorkspace / ".git")
    writeFile(testWorkspace / ".git" / "config", "[core]\n")
    createDir(testWorkspace / "nimcache")
    writeFile(testWorkspace / "nimcache" / "main.c", "int main(){}")
    createDir(testWorkspace / "src")
    writeFile(testWorkspace / "src" / "utils.nim", "proc sum*(): int = 1")
    
  teardown:
    let testWorkspace = getTempDir() / "nimagent_test_workspace"
    if dirExists(testWorkspace):
      removeDir(testWorkspace)

  test "test_sandbox_creates_temp_dir_and_copies_files":
    var sandbox = initSandbox(getTempDir() / "nimagent_test_workspace", "test1")
    
    check sandbox.active == true
    check dirExists(sandbox.sandboxPath)
    check fileExists(sandbox.sandboxPath / "main.nim")
    check dirExists(sandbox.sandboxPath / "src")
    check fileExists(sandbox.sandboxPath / "src" / "utils.nim")
    
    sandbox.destroySandbox()
    check sandbox.active == false
    check not dirExists(sandbox.sandboxPath)
    
  test "test_sandbox_excludes_forbidden_directories":
    var sandbox = initSandbox(getTempDir() / "nimagent_test_workspace", "test2")
    
    check not dirExists(sandbox.sandboxPath / ".git")
    check not fileExists(sandbox.sandboxPath / ".git" / "config")
    check not dirExists(sandbox.sandboxPath / "nimcache")
    check not fileExists(sandbox.sandboxPath / "nimcache" / "main.c")
    
    sandbox.destroySandbox()
    
  test "test_sandbox_rejects_path_traversal":
    expect ValueError:
      discard initSandbox("../some_workspace", "test3")
      
  test "test_sandbox_does_not_modify_original_workspace":
    var sandbox = initSandbox(getTempDir() / "nimagent_test_workspace", "test4")
    
    # Write to sandbox
    writeFile(sandbox.sandboxPath / "main.nim", "echo \"modified\"")
    
    # Original should be untouched
    let origContent = readFile(getTempDir() / "nimagent_test_workspace" / "main.nim")
    check origContent == "echo \"hello\""
    
    sandbox.destroySandbox()
