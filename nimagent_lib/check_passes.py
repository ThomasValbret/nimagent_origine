import os

expected_files = [
    "src/assistant/swarm_profiles.nim",
    "tests/test_swarm_profiles_advanced.nim",
    "tests/test_swarm_profile_routing.nim",
    "docs/architecture/passe58_swarm_profiles_advanced.md",
    "src/assistant/swarm_invocation.nim",
    "tests/test_swarm_invocation.nim",
    "tests/test_swarm_cli_commands.nim",
    "docs/architecture/passe59_swarm_invocation.md",
    "exemples/assistant_swarm_advanced_demo.nim",
    "tests/test_swarm_advanced_scenarios.nim",
    "docs/architecture/passe60_swarm_advanced_scenarios.md",
    "src/assistant/mission_plan.nim",
    "src/assistant/assistant_planner.nim",
    "tests/test_mission_plan.nim",
    "tests/test_assistant_planner.nim",
    "docs/architecture/passe61_mission_planner.md",
    "src/assistant/mission_plan_runtime.nim",
    "tests/test_mission_plan_runtime.nim",
    "tests/test_planner_aware_runner.nim",
    "docs/architecture/passe62_planner_aware_runner.md",
    "src/assistant/mission_plan_render.nim",
    "tests/test_mission_plan_render.nim",
    "tests/test_http_mission_plan.nim",
    "tests/test_front_mission_plan_static.nim",
    "docs/architecture/passe63_mission_plan_ui.md",
    "src/assistant/approval_checkpoint.nim",
    "tests/test_approval_checkpoint.nim",
    "tests/test_http_approval_checkpoint.nim",
    "tests/test_front_approval_static.nim",
    "docs/architecture/passe64_human_approval_checkpoints.md",
    "src/assistant/mission_plan_executor.nim",
    "tests/test_mission_plan_executor.nim",
    "tests/test_stepwise_execution.nim",
    "docs/architecture/passe65_stepwise_execution.md",
    "src/assistant/mission_resume.nim",
    "tests/test_mission_resume.nim",
    "tests/test_plan_resume_after_restart.nim",
    "docs/architecture/passe66_long_task_resume.md",
    "tests/test_http_mission_resume.nim",
    "tests/test_front_resume_static.nim",
    "docs/architecture/passe67_resume_controls.md",
    "tests/test_hostile_plan_resume.nim",
    "tests/test_hostile_approval_replay.nim",
    "tests/test_hostile_http_resume.nim",
    "docs/architecture/passe68_hostile_plan_approval_resume.md",
    "src/assistant/project_workspace.nim",
    "src/assistant/project_ingestion.nim",
    "tests/test_project_workspace.nim",
    "tests/test_project_ingestion.nim",
    "docs/architecture/passe69_project_workspace_ingestion.md",
    "src/assistant/project_workspace_policy.nim",
    "tests/test_project_workspace_policy.nim",
    "tests/test_project_context_tool_boundaries.nim",
    "docs/architecture/passe70_project_workspace_boundaries.md"
]

missing = []
for f in expected_files:
    if not os.path.exists(f):
        missing.append(f)

if missing:
    print("Missing files:")
    for f in missing:
        print(f" - {f}")
else:
    print("All files exist!")

