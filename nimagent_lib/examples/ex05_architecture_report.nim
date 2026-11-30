# ==============================================================================
# Example 05: Architecture Report
# ==============================================================================
# What it does: Generates a read-only architecture report of the project.
# What it does not do: Does not modify files.
# Requires LLM: yes
# Requires project: yes
# Can mutate files: no
# Expected output: An automated Markdown string summarizing the project structure.
# ==============================================================================

import std/os
import nimagent
import std/asyncdispatch

proc main() =
  echo "--- Initializing 05_architecture_report ---"
  
  let options = AssistantOptions(
    sessionId: "ex05_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  let targetPath = getCurrentDir()
  
  # 1. Attach Project
  let project = assistant.attachProjectReadonly(targetPath)
  
  echo "[System] Analyzing architecture... (This will query the LLM)"
  
  # 2. Generate Report
  let report = waitFor assistant.generateArchitectureReport(project)
  
  echo "\n[Architecture Report]\n"
  echo report.markdownContent
  
  assistant.close()

when isMainModule:
  main()
