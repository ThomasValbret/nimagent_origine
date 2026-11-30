import std/[unittest, os, asyncdispatch]
import ../src/nimagent

suite "Public API - RAG Hint Contract Tests":
  setup:
    let tempDir = getTempDir() / "rag_hint_contract_test"
    createDir(tempDir)
    writeFile(tempDir / "hello.nim", "echo \"Hello, World!\"")
    
  teardown:
    let tempDir = getTempDir() / "rag_hint_contract_test"
    removeDir(tempDir)

  test "RAG search returns non-canonical and non-evidence hints":
    let options = AssistantOptions(
      sessionId: "rag_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: false
    )
    let assistant = newAssistant(options)
    let project = assistant.attachProjectReadonly(tempDir)
    
    let buildRes = waitFor assistant.buildProjectRag(project)
    check buildRes.success
    check buildRes.chunksCount > 0
    
    let hits = waitFor assistant.searchProjectRag(project, "hello")
    check hits.len > 0
    for hit in hits:
      check hit.nonCanonical == true
      check hit.usableAsEvidence == false
      
    assistant.close()
