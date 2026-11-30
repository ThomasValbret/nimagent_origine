import std/[unittest, asyncdispatch, options]
import ../src/assistant/assistant_async_runner
import ../src/assistant/assistant_mission
import ../src/assistant/assistant_mode_executor
import ../src/assistant/project_workspace
import ../src/assistant/project_workspace_policy
import ../src/assistant/assistant_runtime_adapter
import ../src/assistant/mission_plan

suite "Passe 72 - Project Aware Runner":
  test "test_project_runner_stores_project_aware_plan":
    let mission = buildAssistantMission("Analyse l'architecture du projet.", "run_1")
    var ws = ProjectWorkspace(rootPath: "/fake/root", files: @[])
    ws.files.add(ProjectFileRef(relativePath: "src/main.nim", allowed: true, kind: pfkCode))
    
    var deps = AssistantExecutionDeps()
    deps.projectBoundary = some(ProjectWorkspacePolicy(workspace: ws))
    
    let res = waitFor executeAssistantRunAsync(mission, deps)
    check res.missionPlan.steps.len == 3
    check res.missionPlan.steps[2].suggestedSwarmProfile == "spCodeArchitectureReviewer"
    
  test "test_project_runner_no_project_falls_back_to_generic_plan":
    let mission = buildAssistantMission("Analyse l'architecture du projet.", "run_2")
    var deps = AssistantExecutionDeps()
    deps.projectBoundary = none(ProjectWorkspacePolicy)
    
    let res = waitFor executeAssistantRunAsync(mission, deps)
    check res.missionPlan.steps.len == 3
    # Le generic plan architecture devrait avoir CodeArchitectureReviewer aussi, mais pas les targetPaths
    check res.missionPlan.steps[1].targetPaths.len == 0
    # Wait, in the generic plan, CodeArchitectureReviewer is at step 1 (0-indexed -> 1).
    check res.missionPlan.steps[1].suggestedSwarmProfile == "spCodeArchitectureReviewer"
