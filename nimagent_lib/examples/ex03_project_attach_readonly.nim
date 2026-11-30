# ==============================================================================
# Example 03: Project Attach Read-only
# ==============================================================================
# What it does: Attaches a project, scans only allowed files, and displays the tree/summary.
# What it does not do: No patches, no file mutations, no LLM queries.
# Requires LLM: no
# Requires project: yes
# Can mutate files: no
# Expected output: Outputs a summary of the project workspace and policy state.
# ==============================================================================

import std/os
import nimagent

proc main() =
  echo "--- Initializing 03_project_attach_readonly ---"
  
  let targetPath = getCurrentDir() # Point to the current project
  echo "Scanning workspace: ", targetPath
  
  let options = AssistantOptions(
    sessionId: "ex03_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  
  # 1. Attach the project in read-only mode
  let project = assistant.attachProjectReadonly(targetPath)
  
  echo "\n[Workspace Summary]"
  echo "Session ID:  ", project.sessionId
  echo "Root Path:   ", project.rootPath
  echo "Policy state: READ-ONLY"
  
  assistant.close()

when isMainModule:
  main()
