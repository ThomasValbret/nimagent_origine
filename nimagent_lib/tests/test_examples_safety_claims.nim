import unittest
import std/[os, strutils]

suite "Examples Safety Claims":
  setup:
    let examplesDir = getCurrentDir() / "examples"
  
  test "All examples contain required safety headers":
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
      let content = readFile(exPath)
      
      check "What it does:" in content
      check "What it does not do:" in content
      check "Requires LLM:" in content
      check "Requires project:" in content
      check "Can mutate files:" in content
      check "Expected output:" in content
      
      # Ensure no full autonomy claims
      check "full autonomy" notin content.toLowerAscii() or "no full autonomy" in content.toLowerAscii()
      
  test "RAG example contains mandatory phrase":
    let ragContent = readFile(examplesDir / "ex04_project_rag_search.nim")
    check "RAG is a hint, never evidence" in ragContent or "RAG is a hint, never evidence." in ragContent


