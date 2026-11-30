import std/[unittest, strutils, os]

suite "Passe 56 - Swarm UI Static Constraints":
  setup:
    let appJs = readFile("web/app.js")
    let indexHtml = readFile("web/index.html")

  test "test_front_displays_session_selector":
    check indexHtml.contains("session-select")
    check appJs.contains("/session/select")

  test "test_front_displays_swarm_panel":
    check indexHtml.contains("swarm-panel")
    check indexHtml.contains("swarm-content")

  test "test_front_reads_swarm_from_audit_or_workspace":
    # The frontend should read from /audit/last or /workspace/last to populate Swarm
    check appJs.contains("/audit/last")
    check appJs.contains("/workspace/last")
    check appJs.contains("SubagentProfile")

  test "test_front_does_not_reference_patch_endpoint":
    check not appJs.contains("/applyPatch")
    check not appJs.contains("/patch")
    
  test "test_front_does_not_reference_promotion_endpoint":
    check not appJs.contains("/promote")
    check not appJs.contains("/promotion")

  test "test_front_does_not_expose_spawn_button":
    check not appJs.contains("/subagent/spawn")
    check not indexHtml.contains("id=\"spawn-btn\"")
    
  test "test_front_does_not_expose_memory_write_button":
    check not appJs.contains("/memory/write")
    check not indexHtml.contains("id=\"memory-write-btn\"")
