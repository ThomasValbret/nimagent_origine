import std/[unittest, asyncdispatch, os, strutils]
import ../src/nimagent

suite "Public API - Memory Tests":
  setup:
    if fileExists("memory_test_session_memory.json"):
      removeFile("memory_test_session_memory.json")

  teardown:
    if fileExists("memory_test_session_memory.json"):
      removeFile("memory_test_session_memory.json")

  test "remember normal memory and retrieve it":
    let options = AssistantOptions(
      sessionId: "memory_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: true
    )
    let assistant = newAssistant(options)
    
    let writeRes = waitFor assistant.remember("je préfère manger de la Pizza.")
    check writeRes.success
    check writeRes.memoryId.len > 0
    
    let searchRes = waitFor assistant.searchMemory("Pizza")
    check searchRes.len > 0
    check searchRes[0].content.contains("Pizza")
    
    assistant.close()

  test "remember sensitive memory is rejected":
    let options = AssistantOptions(
      sessionId: "memory_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: true
    )
    let assistant = newAssistant(options)
    
    expect NimAgentPublicError:
      discard waitFor assistant.remember("My password is supersecret123")
      
    assistant.close()
