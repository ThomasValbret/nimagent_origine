# ==============================================================================
# NimAgent - Examples Public Import Verification
# ==============================================================================

import std/[unittest, os, strutils]

suite "Examples Public Import Verification":

  test "All 9 official examples use only public API imports":
    let examples = @[
      "ex01_chat_basic.nim",
      "ex02_personal_memory.nim",
      "ex03_project_attach_readonly.nim",
      "ex04_project_rag_search.nim",
      "ex05_architecture_report.nim",
      "ex06_debug_dryrun_sandbox.nim",
      "ex07_mission_loop_safe_steps.nim",
      "ex08_background_jobs.nim",
      "ex09_provider_benchmark.nim"
    ]
    
    let examplesDir = "examples"
    check dirExists(examplesDir)
    
    for ex in examples:
      let path = examplesDir / ex
      check fileExists(path)
      
      let content = readFile(path)
      let lines = content.splitLines()
      
      for line in lines:
        let trimmed = line.strip()
        if trimmed.startsWith("import "):
          # The import statement must only import standard library or public facade
          # It must NOT import internal files/directories like assistant/, providers/base, etc.
          let imported = trimmed["import ".len .. ^1]
          
          # A list of forbidden internal keywords
          let forbiddenKeywords = @[
            "assistant/", "providers/", "memory/", "swarm/",
            "validation/", "contextual_safety_runtime/", "core/",
            "crypto/", "gateway/", "utils/"
          ]
          
          for kw in forbiddenKeywords:
            check kw notin imported
