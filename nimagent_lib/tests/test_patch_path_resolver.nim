import std/[unittest, os]
import ../src/contextual_safety_runtime/patch/patch_path_resolver
import ../src/core/security

suite "Patch Path Resolver":
  setup:
    let ws = getCurrentDir() / "test_workspace"
    createDir(ws)
    # create a file to test with if necessary
    
  teardown:
    removeDir(getCurrentDir() / "test_workspace")

  test "Relative path is resolved to absolute":
    let res = normalizePatchTargetPath(getCurrentDir() / "test_workspace", "math.nim")
    check res.relative == "math.nim"
    check res.absolute == absolutePath(getCurrentDir() / "test_workspace" / "math.nim")
    check res.workspaceRoot == absolutePath(getCurrentDir() / "test_workspace")

  test "Absolute path inside workspace is accepted":
    let absPath = absolutePath(getCurrentDir() / "test_workspace" / "sub" / "math.nim")
    let res = normalizePatchTargetPath(getCurrentDir() / "test_workspace", absPath)
    check res.relative == "sub" & $DirSep & "math.nim"
    check res.absolute == absPath

  test "Absolute path outside workspace is rejected":
    let absPath = "/tmp/outside.nim"
    expect PathResolveError:
      discard normalizePatchTargetPath(getCurrentDir() / "test_workspace", absPath)

  test "Path traversal is rejected":
    expect PathResolveError:
      discard normalizePatchTargetPath(getCurrentDir() / "test_workspace", "../outside.nim")
    
    expect PathResolveError:
      discard normalizePatchTargetPath(getCurrentDir() / "test_workspace", "sub/../../outside.nim")

  test "Forbidden path is rejected":
    # the generic validator forbids /etc, etc.
    expect PathResolveError:
      discard normalizePatchTargetPath("/etc", "passwd")
      
  test "rawViewMatchesTarget checks correctly":
    let res = normalizePatchTargetPath(getCurrentDir() / "test_workspace", "src/math.nim")
    let root = res.workspaceRoot
    
    check rawViewMatchesTarget(root / "src/math.nim", res) == true
    check rawViewMatchesTarget("src/math.nim", res) == true
    check rawViewMatchesTarget("math.nim", res) == false
    check rawViewMatchesTarget(root / "src/other.nim", res) == false
