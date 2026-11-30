import std/[unittest, strutils, os]

suite "Passe 99 - Front Model Suitability Static Tests":
  test "test_front_has_no_ignore_model_gate_button":
    let appJsPath = "web/app.js"
    let indexHtmlPath = "web/index.html"
    
    if fileExists(appJsPath):
      let content = readFile(appJsPath)
      check not content.contains("ignoreModelGate")
      check not content.contains("forceDebug")
      check not content.contains("allowPatch")
      check not content.contains("allowPromotion")
      check not content.contains("autoSwitchModel")
      
    if fileExists(indexHtmlPath):
      let content = readFile(indexHtmlPath)
      check not content.contains("ignoreModelGate")
      check not content.contains("forceDebug")
      check not content.contains("allowPatch")
      check not content.contains("allowPromotion")
      check not content.contains("autoSwitchModel")
