# ==============================================================================
# Example 07: Mission Loop Safe Steps
# ==============================================================================
# What it does: Executes bounded mission steps with safe loop limits and
#               policy checkpoints.
# What it does not do: Does not run indefinitely without supervision.
# Requires LLM: yes
# Requires project: no
# Can mutate files: no
# Expected output: SafeMissionResult describing completed and/or blocked steps.
# ==============================================================================

import std/[asyncdispatch]
import nimagent

proc main() =
  echo "--- Initializing 07_mission_loop_safe_steps ---"
  
  # 1. Initialize Assistant
  let options = AssistantOptions(
    sessionId: "ex07_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false,
    maxMissionSteps: 5
  )
  let assistant = newAssistant(options)
  
  # 2. Run Safe Mission Loop
  let objective = "Analyze the codebase structure and count files."
  echo "[System] Running safe mission loop with objective: '", objective, "'"
  
  let result = waitFor assistant.runSafeSteps(objective, maxSteps = 3)
  
  # 3. Print results
  echo "\n[Mission Results]"
  echo "Stop Reason:     ", result.stopReason
  echo "Completed Steps: ", result.completedSteps
  echo "Blocked Step:    ", result.blockedStep
  
  if result.warnings.len > 0:
    echo "Warnings:        ", result.warnings
    
  assistant.close()

when isMainModule:
  main()
