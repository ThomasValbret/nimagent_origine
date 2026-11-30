# ==============================================================================
# NimAgent - External Consumer Smoke Tests
# ==============================================================================

import std/[unittest, os, osproc, strutils]

suite "External Consumer Integration Smoke Check":

  test "Minimal project importing nimagent must compile and execute successfully":
    let tempDir = getTempDir() / "nimagent_smoke_consumer"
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
    sessionId: "external_smoke_test_session",
    workspaceRoot: ".",
    providerName: "mock",
    modelName: "mock-model",
    memoryEnabled: false
  )
  
  let assistant = newAssistant(options)
  let response = await assistant.chat("De quoi parle ce dépôt ?")
  
  doAssert response.output == "Mock public response"
  assistant.close()

waitFor runConsumer()
echo "SUCCESS"
"""
    
    let consumerFile = tempDir / "consumer.nim"
    writeFile(consumerFile, consumerSource)
    
    # We execute compilation and run, adding the absolute path to `src` as a path flag.
    # This simulates importing the library as if it was installed by Nimble.
    let absoluteSrc = absolutePath("src")
    
    let cmd = "nim c -r --path:" & quoteShell(absoluteSrc) & " --hints:off --warnings:off " & quoteShell(consumerFile)
    let (output, exitCode) = execCmdEx(cmd)
    
    checkpoint("Output:\n" & output)
    check exitCode == 0
    check "SUCCESS" in output
