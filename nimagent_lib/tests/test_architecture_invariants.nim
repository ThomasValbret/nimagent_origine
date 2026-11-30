import unittest
import os
import strutils

proc scanImports(filePath: string): seq[string] =
  result = @[]
  if not fileExists(filePath): return
  let content = readFile(filePath)
  for line in content.splitLines():
    let t = line.strip()
    if t.startsWith("import "):
      let idx = t.find("import ")
      let imports = t[idx+7 .. ^1].split(",")
      for imp in imports:
        result.add(imp.strip())
    elif t.startsWith("from "):
      let parts = t.split(" ")
      if parts.len >= 2:
        result.add(parts[1].strip())

suite "Architecture Invariants (Axe 1)":
  test "test_no_duplicate_tool_registry":
    check fileExists("src/tools/registry.nim")
    check not fileExists("src/assistant/registry.nim")
    
  test "test_no_duplicate_react_runner_in_assistant":
    let content = readFile("src/assistant/assistant_mode_executor.nim")
    check not content.contains("proc run(agent")

  test "test_no_duplicate_subagent_base":
    check fileExists("src/swarm/subagent.nim")
    check not fileExists("src/assistant/subagent.nim")

  test "test_assistant_does_not_import_patch_modules_directly_except_gateways":
    for file in walkDirRec("src/assistant"):
      if file.endsWith(".nim"):
        let content = readFile(file)
        if file.endsWith("assistant_daemon.nim") or file.endsWith("assistant_http_server.nim") or file.endsWith("patch_observability.nim") or file.endsWith("final_promotion_gate.nim") or file.endsWith("promotion_observability.nim") or file.endsWith("assistant_full_project_debug_demo.nim") or file.endsWith("assistant_async_runner.nim") or file.endsWith("mission_plan_executor.nim") or file.endsWith("approval_checkpoint.nim"):
          continue 
        check not content.contains("promote_patch")
        check not content.contains("sandbox_patch_apply")

  test "test_project_rag_never_imports_promote_patch":
    let content = readFile("src/assistant/project_rag_index.nim")
    check not content.contains("promote_patch")
    check not content.contains("patch_proposal")

  test "test_mission_loop_never_imports_run_command_tool":
    let content = readFile("src/assistant/mission_loop.nim")
    check not content.contains("run_command_tool")
    check not content.contains("osproc")
    
  test "test_frontend_has_no_dangerous_routes":
    let content = readFile("src/assistant/assistant_http_server.nim")
    check not content.contains("handleRunCmd")
    check not content.contains("handleExecute")
