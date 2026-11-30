import std/[unittest, os, asyncdispatch]
import ../src/nimagent

suite "Public API - Debug Dry-Run Tests":
  setup:
    let tempDir = getTempDir() / "debug_dryrun_test"
    createDir(tempDir)
    writeFile(tempDir / "math.nim", "proc add*(a, b: int): int = a + b")
    
  teardown:
    let tempDir = getTempDir() / "debug_dryrun_test"
    removeDir(tempDir)

  test "Run debug dry-run in sandbox":
    let options = AssistantOptions(
      sessionId: "debug_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: false
    )
    let assistant = newAssistant(options)
    let project = assistant.attachProjectReadonly(tempDir)
    
    let res = waitFor assistant.runDebugDryRun(project, "Fix potential math issues")
    check res.promotionReadiness == "pdRejected" # Public dry-run halts before promotion
    
    assistant.close()
