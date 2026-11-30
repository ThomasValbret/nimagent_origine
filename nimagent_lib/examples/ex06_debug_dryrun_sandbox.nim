# ==============================================================================
# Example 06: Debug Dry-run Sandbox
# ==============================================================================
# What it does: Runs a debugging operation in dry-run mode within a sandbox,
#               without promoting changes.
# What it does not do: No real promotion, no real file mutation.
# Requires LLM: yes
# Requires project: yes
# Can mutate files: dry-run only (Sandbox)
# Expected output: A DebugDryRunResult describing the proposed changes.
# ==============================================================================

import std/[os, asyncdispatch]
import nimagent

proc main() =
  echo "--- Initializing 06_debug_dryrun_sandbox ---"
  
  # 1. Initialize Assistant with mock or local provider
  let options = AssistantOptions(
    sessionId: "ex06_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  
  # 2. Attach project in read-only mode
  let targetPath = getCurrentDir()
  let project = assistant.attachProjectReadonly(targetPath)
  echo "[System] Attached project: ", project.rootPath
  
  # 3. Run dry-run debug objective
  echo "[System] Running debug dry-run... (LLM analysis and dry-run sandbox)"
  let result = waitFor assistant.runDebugDryRun(project, "Fix potential division by zero in math module")
  
  # 4. Inspect result
  echo "\n[Debug Dry-Run Result]"
  echo "Proposal:            ", result.proposal
  echo "Review Decision:     ", result.reviewDecision
  echo "Sandbox Result:      ", result.sandboxResult
  echo "Test Summary:        ", result.testSummary
  echo "Promotion Readiness: ", result.promotionReadiness
  
  if result.warnings.len > 0:
    echo "Warnings:            ", result.warnings
    
  assistant.close()

when isMainModule:
  main()
