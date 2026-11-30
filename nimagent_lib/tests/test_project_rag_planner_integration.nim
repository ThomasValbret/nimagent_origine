import std/[unittest, os, tables, options, strutils]
import ../src/assistant/project_workspace
import ../src/assistant/project_ingestion
import ../src/assistant/project_rag_index
import ../src/assistant/assistant_mission
import ../src/assistant/project_aware_planner
import ../src/assistant/mission_plan

suite "Passe 84 - Project RAG Planner Integration":
  setup:
    let tempDir = getTempDir() / "nimagent_test_rag_planner"
    removeDir(tempDir)
    createDir(tempDir)
    createDir(tempDir / "src")
    
    writeFile(tempDir / "src" / "math.nim", "proc add*(a, b: int): int = a + b")
    
    var ws = ProjectWorkspace(rootPath: tempDir)
    scanProjectWorkspace(ws)

  test "test_rag_planner_targets_allowed_files_only":
    var index = buildRagIndex(ws)
    var mission = AssistantMission(id: "m1", userPrompt: "corrige bug dans math")
    
    let plan = buildProjectAwarePlan(mission, ws, some(index))
    
    check plan.audit["projectRagUsed"] == "true"
    check plan.audit["ragUsedAsHint"] == "true"
    check plan.audit["ragUsedAsEvidence"] == "false"
    check plan.audit["freshContextRequiredAfterRag"] == "true"
    check "src/math.nim" in plan.audit["ragSuggestedPaths"]
    
    # Verify the first step targets the file and requires fresh context
    check plan.steps[0].targetPaths.contains("src/math.nim")
    check plan.steps[0].kind == pskReadContext

  test "test_rag_planner_falls_back_to_tree_when_no_results":
    var index = buildRagIndex(ws)
    var mission = AssistantMission(id: "m2", userPrompt: "corrige bug dans stringutils")
    
    let plan = buildProjectAwarePlan(mission, ws, some(index))
    
    check plan.audit["projectRagUsed"] == "true"
    check plan.audit["ragResultsCount"] == "0"
    
    # It should fallback to default logic finding test/main src files
    check "src/math.nim" in plan.steps[0].targetPaths

  test "test_rag_stale_result_forces_fresh_context":
    var index = buildRagIndex(ws)
    sleep(1100)
    writeFile(tempDir / "src" / "math.nim", "proc add*(a, b: int): int = a + b + c")
    
    var mission = AssistantMission(id: "m3", userPrompt: "corrige bug dans math")
    let plan = buildProjectAwarePlan(mission, ws, some(index))
    
    check plan.audit["ragStaleResultsCount"] == "1"
    check plan.audit["freshContextRequiredAfterRag"] == "true"
