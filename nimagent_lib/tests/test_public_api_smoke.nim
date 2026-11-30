import std/[unittest, asyncdispatch, os]
import ../src/nimagent

suite "Public API - Smoke Tests":
  test "newAssistant, chat, and close":
    let options = AssistantOptions(
      sessionId: "smoke_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: false
    )
    let assistant = newAssistant(options)
    check not assistant.isNil
    
    let response = waitFor assistant.chat("Hello!")
    check response.output == "Mock public response"
    
    assistant.close()
