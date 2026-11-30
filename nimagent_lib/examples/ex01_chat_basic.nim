# ==============================================================================
# Example 01: Chat Basic
# ==============================================================================
# What it does: Creates a minimal local assistant, sends a message, and displays a response.
# What it does not do: No memory, no project attached, no background jobs, no tool execution. No complete autonomy.
# Requires LLM: yes
# Requires project: no
# Can mutate files: no
# Expected output: The agent answers a simple greeting.
# ==============================================================================

import nimagent
import std/asyncdispatch

proc main() =
  echo "--- Initializing 01_chat_basic ---"
  
  # 1. Initialize options and the Assistant
  let options = AssistantOptions(
    sessionId: "ex01_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  
  # 2. Chat
  echo "\nUser: Hello! Who are you?"
  let response = waitFor assistant.chat("Hello! Who are you?")
  echo "\nAgent: ", response.output
  
  # 3. Clean up
  assistant.close()

when isMainModule:
  main()
