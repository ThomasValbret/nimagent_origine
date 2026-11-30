import unittest
import std/[os, strutils]

suite "Examples Documentation Links":
  setup:
    let examplesDir = getCurrentDir() / "examples"
  
  test "README in examples matches example names":
    let readmePath = examplesDir / "README.md"
    check fileExists(readmePath)
    
    let content = readFile(readmePath)
    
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

    
    for ex in examples:
      check ex in content
