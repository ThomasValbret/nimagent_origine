# ==============================================================================
# NimAgent - Swarm Prompt Resource Loading Validation
# ==============================================================================

import std/[unittest, os, osproc, strutils]

suite "Release Prompt Resource Loading Validation":

  test "Swarm role prompts must be successfully resolved and compiled from installed package":
    let tempDir = getTempDir() / "nimagent_release_resource_consumer"
    createDir(tempDir)
    
    defer:
      try:
        removeDir(tempDir)
      except:
        discard
        
    let consumerSource = """
import std/[asyncdispatch]
import nimagent

proc runConsumer() {.async.} =
  let options = AssistantOptions(
    sessionId: "external_resource_test_session",
    workspaceRoot: ".",
    providerName: "mock",
    modelName: "mock-model",
    memoryEnabled: false
  )
  
  let assistant = newAssistant(options)
  # /review coder triggers swarm delegation and loads coder.md template internally.
  # This verifies coder.md is present at compile time of this client code.
  let response = await assistant.chat("/review coder")
  
  doAssert response.output.len > 0
  assistant.close()

waitFor runConsumer()
echo "PROMPT_LOAD_SUCCESS"
"""
    
    let consumerFile = tempDir / "consumer.nim"
    writeFile(consumerFile, consumerSource)
    
    # Write nimble file for dependency resolution
    let nimbleSource = """
version       = "0.1.0"
author        = "consumer"
description   = "test"
license       = "MIT"

requires "nim >= 2.0.0"
requires "nimagent"
"""
    writeFile(tempDir / "consumer.nimble", nimbleSource)
    
    # We must first ensure nimagent is installed, but since this test runs as part of the pipeline,
    # it will run when nimble has installed the package. If not installed, nimble path will fail,
    # so we verify and resolve path.
    let (pkgPath, exitCodePath) = execCmdEx("nimble path nimagent")
    if exitCodePath != 0:
      checkpoint("nimagent package not installed globally. Skipping compilation test.")
    else:
      # Compile and run using nimble from the temp directory to resolve the global package
      let cmd = "cd " & quoteShell(tempDir) & " && nimble c -r consumer.nim"
      let (output, exitCode) = execCmdEx(cmd)
      
      checkpoint("Output:\n" & output)
      check exitCode == 0
      check "PROMPT_LOAD_SUCCESS" in output
