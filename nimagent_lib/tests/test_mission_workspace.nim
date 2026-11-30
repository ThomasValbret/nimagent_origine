import std/[unittest, tables, strutils]
import ../src/assistant/mission_workspace

suite "Mission Workspace":
  test "test_workspace_creates_mission_scope":
    let ws = initMissionWorkspace("m-123", "/project/root", {wpRead, wpWriteNote})
    check ws.missionId == "m-123"
    check ws.rootPath == "/project/root"
    check ws.items.len == 0
    check wpRead in ws.permissions

  test "test_workspace_adds_note_without_filesystem_write":
    var ws = initMissionWorkspace("m-124", "/", {wpRead, wpWriteNote})
    
    let note = WorkspaceItem(
      kind: wikNote,
      title: "Design Decision",
      content: "Use SQLite for fast local lookups."
    )
    
    let id = ws.addWorkspaceItem(note)
    check id != ""
    check ws.items.len == 1
    check ws.warnings.len == 0
    check ws.items[0].kind == wikNote

  test "test_workspace_records_context_view_reference":
    var ws = initMissionWorkspace("m-125", "/", {wpRead})
    
    let cv = WorkspaceItem(
      kind: wikContextView,
      title: "View src/main.nim",
      sourcePath: "src/main.nim",
      content: "proc main() = echo 1"
    )
    
    let id = ws.addWorkspaceItem(cv)
    check ws.items.len == 1
    check ws.items[0].sourcePath == "src/main.nim"

  test "test_workspace_records_memory_candidate_without_commit":
    var ws = initMissionWorkspace("m-126", "/", {wpRead, wpWriteNote})
    
    let mem = WorkspaceItem(
      kind: wikMemoryCandidate,
      title: "Memory: User loves Nim",
      content: "User loves Nim"
    )
    
    let id = ws.addWorkspaceItem(mem)
    check ws.items.len == 1
    # Workspace records the candidate but does not persist it to the database
    check ws.items[0].kind == wikMemoryCandidate

  test "test_workspace_records_subagent_result_readonly":
    var ws = initMissionWorkspace("m-127", "/", {wpRead})
    
    let sub = WorkspaceItem(
      kind: wikSubAgentResult,
      title: "Review of file",
      content: "File is missing tests."
    )
    
    let id = ws.addWorkspaceItem(sub)
    check ws.items.len == 1
    check ws.warnings.len == 0
    check ws.items[0].kind == wikSubAgentResult

  test "test_workspace_does_not_allow_promotion_by_default":
    # Emulate amDebug mission
    let ws = initMissionWorkspace("m-128", "/", {wpRead, wpWriteNote, wpPatchProposal, wpSandbox})
    
    check wpPromote notin ws.permissions

  test "test_workspace_permissions_block_patch_items_when_readonly":
    var ws = initMissionWorkspace("m-129", "/", {wpRead}) # Readonly, no wpWriteNote or wpWriteArtifact
    
    let draft = WorkspaceItem(
      kind: wikDraft,
      title: "Proposed Patch",
      content: "..."
    )
    
    let id = ws.addWorkspaceItem(draft)
    check id == ""
    check ws.items.len == 0
    check ws.warnings.len == 1
    check ws.warnings[0] == "Tentative d'ajout d'une note bloquée par permission: Proposed Patch"

  test "test_workspace_summary_lists_sources_notes_artifacts":
    var ws = initMissionWorkspace("m-130", "/var/project", {wpRead, wpWriteNote, wpWriteArtifact})
    
    discard ws.addWorkspaceItem(WorkspaceItem(kind: wikSource, title: "file.txt"))
    discard ws.addWorkspaceItem(WorkspaceItem(kind: wikNote, title: "idea"))
    discard ws.addWorkspaceItem(WorkspaceItem(kind: wikArtifact, title: "report.md"))
    
    let summary = ws.renderWorkspaceSummary()
    check summary.contains("Root: /var/project")
    check summary.contains("- Sources & Vues lues: 1")
    check summary.contains("- Notes & Décisions: 1")
    check summary.contains("- Artefacts: 1")
