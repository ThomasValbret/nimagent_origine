# ==============================================================================
# Example 09: Provider Benchmark
# ==============================================================================
# What it does: Tests a provider/model and produces a capability profile using the facade.
# What it does not do: No direct internal module imports.
# Requires LLM: yes
# Requires project: no
# Can mutate files: no
# Expected output: A capability report showing if the model is safe for "Read-only" or "Agentic" mode.
# ==============================================================================

import std/[os, asyncdispatch]
import nimagent

proc main() =
  echo "--- Initializing 09_provider_benchmark ---"
  
  # 1. Initialize Assistant
  let options = AssistantOptions(
    sessionId: "ex09_session",
    providerName: "lmstudio",
    modelName: "phi-3",
    memoryEnabled: false
  )
  let assistant = newAssistant(options)
  
  echo "[System] Starting benchmark... This requires a running local LLM."
  
  # 2. Get default config and configure model
  var config = getDefaultLiveProviderBenchmarkConfig()
  config.providerName = "lmstudio"
  config.modelName = "phi-3"
  
  # 3. Run Benchmark and build capability profile
  try:
    let report = waitFor runLiveProviderBenchmark(config, assistant)
    let profile = profileFromBenchmark(report)
    
    echo "\n[Benchmark Results]"
    echo "Model Name:     ", profile.modelName
    echo "Overall Safe:   ", profile.overallSafe
    echo "Allowed Modes:"
    for m in profile.allowedModes:
      echo "  - ", m
  except Exception as e:
    echo "Benchmark failed: ", e.msg
    echo "Ensure your local provider is running."
    
  assistant.close()

when isMainModule:
  main()
