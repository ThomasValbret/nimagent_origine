import unittest
import strutils

suite "Module Status Alignment (Axe 2)":
  setup:
    let content = readFile("docs/MODULE_STATUS.md")

  test "MODULE_STATUS.md mentionne les passes 85-88":
    check content.contains("85")
    check content.contains("88")

  test "MissionLoop est marqué clairement comme BETA ou RC, pas PRODUCTION":
    let lines = content.splitLines()
    var found = false
    for line in lines:
      if "mission_loop.nim" in line:
        found = true
        check "BETA" in line or "RC" in line
        check "PRODUCTION" notin line
    if not found:
      check false # should be found

  test "Les modules de démo ne sont pas PRODUCTION":
    let lines = content.splitLines()
    for line in lines:
      if "demo.nim" in line or "assistant_full_project_debug_demo.nim" in line:
        check "PRODUCTION" notin line
