import std/[unittest, os]
import ../src/nimagent

suite "Public API - Project Read-only Tests":
  test "attach project successfully and handle missing path":
    let options = AssistantOptions(
      sessionId: "project_test_session",
      providerName: "mock",
      modelName: "mock-model",
      memoryEnabled: false
    )
    let assistant = newAssistant(options)
    
    # Attach current directory
    let target = getCurrentDir()
    let project = assistant.attachProjectReadonly(target)
    check project.rootPath == target
    check project.sessionId == "project_test_session"
    
    # Try attaching non-existent directory
    expect NimAgentPublicError:
      discard assistant.attachProjectReadonly("this_directory_does_not_exist_xyz")
      
    assistant.close()
