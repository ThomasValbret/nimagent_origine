import unittest
import std/[os, osproc]

suite "Examples Compilation":
  setup:
    let examplesDir = getCurrentDir() / "examples"
  
  test "All numbered examples compile (nim check)":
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
      let exPath = examplesDir / ex
      check fileExists(exPath)
      
      let (output, exitCode) = execCmdEx("nim check --path:src --hints:off " & quoteShell(exPath))
      if exitCode != 0:
        echo "Failed to compile: ", ex
        echo output
      check exitCode == 0
