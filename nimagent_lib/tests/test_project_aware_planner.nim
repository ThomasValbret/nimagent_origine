import std/unittest
import ../src/assistant/project_aware_planner
import ../src/assistant/project_workspace
import ../src/assistant/assistant_mission
import ../src/assistant/mission_plan

proc createMockWorkspace(): ProjectWorkspace =
  result = ProjectWorkspace(rootPath: "/fake/root", files: @[])
  result.files.add(ProjectFileRef(relativePath: "src/main.nim", allowed: true, kind: pfkCode))
  result.files.add(ProjectFileRef(relativePath: "src/assistant/foo.nim", allowed: true, kind: pfkCode))
  result.files.add(ProjectFileRef(relativePath: "tests/test_foo.nim", allowed: true, kind: pfkTest))
  result.files.add(ProjectFileRef(relativePath: "README.md", allowed: true, kind: pfkDoc))
  result.files.add(ProjectFileRef(relativePath: "config.nims", allowed: true, kind: pfkConfig))
  result.files.add(ProjectFileRef(relativePath: ".env", allowed: false, kind: pfkUnknown))
  result.files.add(ProjectFileRef(relativePath: ".git/config", allowed: false, kind: pfkUnknown))

suite "Passe 72 - Project Aware Planner":
  setup:
    let ws = createMockWorkspace()

  test "test_project_planner_uses_tree_summary":
    let mission = buildAssistantMission("quelque chose de générique", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    check plan.steps.len == 2
    check plan.steps[0].contextViewKinds == @["tree"]
    
  test "test_project_planner_targets_allowed_files_only":
    let mission = buildAssistantMission("analyse l'architecture", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    var allTargets: seq[string] = @[]
    for step in plan.steps:
      allTargets.add(step.targetPaths)
    check allTargets.contains("src/main.nim")
    check allTargets.contains("src/assistant/foo.nim")

  test "test_project_planner_ignores_env_and_git":
    let mission = buildAssistantMission("analyse les risques", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    var allTargets: seq[string] = @[]
    for step in plan.steps:
      allTargets.add(step.targetPaths)
    check not allTargets.contains(".env")
    check not allTargets.contains(".git/config")
    
  test "test_project_planner_architecture_suggests_code_architecture_reviewer":
    let mission = buildAssistantMission("Analyse l'architecture du projet.", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    check plan.steps[2].suggestedSwarmProfile == "spCodeArchitectureReviewer"
    check plan.steps[1].contextViewKinds == @["skeleton"]
    check plan.steps[2].forbiddenActions.contains("patch")
    
  test "test_project_planner_risk_suggests_risk_reviewer":
    let mission = buildAssistantMission("Quels sont les risques ?", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    check plan.steps[1].suggestedSwarmProfile == "spRiskReviewer"
    check plan.steps[0].targetPaths.contains("config.nims")
    check plan.steps[1].forbiddenActions.contains("patch")
    
  test "test_project_planner_docs_prefers_readme_and_docs":
    let mission = buildAssistantMission("Résume le projet", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    check plan.steps[1].suggestedSwarmProfile == "spDocumentAnalyst"
    check plan.steps[0].targetPaths.contains("README.md")
    
  test "test_project_planner_debug_marks_patch_dry_run":
    let mission = buildAssistantMission("Corrige ce bug", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    check plan.steps[1].kind == pskPatchProposalDryRun
    check plan.steps[1].forbiddenActions.contains("promotion")
    check plan.steps[2].requiresApproval == true
    check plan.steps[0].targetPaths.contains("tests/test_foo.nim")
    check plan.steps[0].targetPaths.contains("src/main.nim")
    
  test "test_project_planner_never_reads_raw_automatically":
    let mission = buildAssistantMission("Analyse l'architecture", "run_1")
    let plan = buildProjectAwarePlan(mission, ws)
    for step in plan.steps:
      check not step.contextViewKinds.contains("raw")
      check not step.contextViewKinds.contains("raw-range")
