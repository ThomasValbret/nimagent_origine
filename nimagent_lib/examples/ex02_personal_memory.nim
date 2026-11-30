# ==============================================================================
# Example 02: Personal Memory
# ==============================================================================
# What it does: Adds a user preference, passes through a MemoryCandidateGate, and recalls memory.
# What it does not do: No wild persistence, explicit memory gate only, secrets are rejected. No full autonomy.
# Requires LLM: yes
# Requires project: no
# Can mutate files: no (Local disk memory file writes only)
# Expected output: The agent learns a fact and correctly answers a question about it.
# ==============================================================================

import std/os
import nimagent
import std/asyncdispatch

proc main() =
  echo "--- Initializing 02_personal_memory ---"
  
  # Initialize Options with memory enabled
  let options = AssistantOptions(
    sessionId: "ex02_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: true
  )
  let assistant = newAssistant(options)
  let memoryFile = "ex02_session_memory.json"
  
  echo "\nUser: My favorite color is Quantum Blue."
  discard waitFor assistant.remember("My favorite color is Quantum Blue. Please remember this.")
  
  # Simulate a new session or a later question
  echo "\nUser: What is my favorite color?"
  let answer = waitFor assistant.chat("What is my favorite color?")
  echo "\nAgent: ", answer.output
  
  assistant.close()
  
  if fileExists(memoryFile):
    echo "\n[System] Memory file successfully created: ", memoryFile

when isMainModule:
  main()
