import std/[unittest, asyncdispatch, options, os]
import ../src/nimagent

suite "Public API - Sync/Async Contracts":
  test "verify sync/async return types":
    let options = AssistantOptions(
      sessionId: "contract_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: true
    )
    
    # 1. newAssistant must be synchronous
    let assistant = newAssistant(options)
    check assistant is AssistantHandle
    
    # 2. attachProjectReadonly must be synchronous
    let project = assistant.attachProjectReadonly(getCurrentDir())
    check project is ProjectHandle
    
    # 3. listJobs must be synchronous
    let jobs = assistant.listJobs()
    check jobs is seq[PublicBackgroundJob]
    
    # 4. chat must be asynchronous (Future)
    let chatFut = assistant.chat("Hello")
    check chatFut is Future[ChatResponse]
    
    # 5. remember must be asynchronous (Future)
    let rememberFut = assistant.remember("Remember me")
    check rememberFut is Future[MemoryWriteResult]
    
    # 6. buildProjectRag must be asynchronous (Future)
    let ragFut = assistant.buildProjectRag(project)
    check ragFut is Future[ProjectRagBuildResult]
    
    # 7. generateArchitectureReport must be asynchronous (Future)
    let reportFut = assistant.generateArchitectureReport(project)
    check reportFut is Future[ArchitectureReportResult]
    
    # 8. runDebugDryRun must be asynchronous (Future)
    let debugFut = assistant.runDebugDryRun(project, "debug")
    check debugFut is Future[DebugDryRunResult]
    
    # 9. runSafeSteps must be asynchronous (Future)
    let safeFut = assistant.runSafeSteps("objective", 3)
    check safeFut is Future[SafeMissionResult]
    
    # Clean up and avoid unawaited futures warnings
    discard waitFor chatFut
    discard waitFor rememberFut
    discard waitFor ragFut
    discard waitFor reportFut
    discard waitFor debugFut
    discard waitFor safeFut
    
    assistant.close()
