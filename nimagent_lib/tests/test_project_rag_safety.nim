import std/[unittest, os, tables, asyncdispatch, strutils]
import ../src/assistant/[project_workspace, project_rag_index, project_rag_provider, project_ingestion]
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/patch/[patch_types, patch_validator]
import ../src/contextual_safety_runtime/reflection/[action_types, reflection_types]
import ../src/contextual_safety_runtime/router/intent_router
import ../src/contextual_safety_runtime/context/context_window

suite "Passe 83 - Project RAG Safety":
  setup:
    let tempDir = getTempDir() / "nimagent_test_rag_safety"
    createDir(tempDir)
    createDir(tempDir / "src")
    writeFile(tempDir / "src" / "math.nim", "proc add(a,b:int):int = a+b")

  teardown:
    removeDir(getTempDir() / "nimagent_test_rag_safety")

  test "test_project_rag_does_not_enable_patch":
    var ws = initProjectWorkspace("dummy", getTempDir() / "nimagent_test_rag_safety")
    scanProjectWorkspace(ws)
    var index = buildRagIndex(ws)
    let view = getRagHypothesisView(ws, index, "math")
    check view.kind == cvHypothesis
    check view.metadata["ragUsedAsEvidence"] == "false"
    check view.metadata["nonCanonical"] == "true"

  test "test_project_rag_result_cannot_satisfy_patch_validator":
    var ws = initProjectWorkspace("dummy", getTempDir() / "nimagent_test_rag_safety")
    scanProjectWorkspace(ws)
    var index = buildRagIndex(ws)
    let view = getRagHypothesisView(ws, index, "math")
    
    let profile = routeIntent("patch src/math.nim")
    let policy = ContextPolicy(workspaceRoot: ws.rootPath, allowPatch: true, allowRaw: true, maxInputTokens: 1000)
    
    var cw = initContextWindow(policy)
    discard cw.addView(view)

    var proposal = PatchProposal(
      relatedAction: ActionRequest(kind: akProposePatch, targetPath: "src/math.nim"),
      hunks: @[PatchHunk(targetPath: "src/math.nim", oldStart: 1, oldEnd: 1, newContent: "proc add(a,b,c:int):int = a+b+c")]
    )
    
    let reflection = Reflection(stage: rsPrePatch, decision: rdContinue)
    let report = validatePatchProposal(proposal, profile, cw, reflection, policy)
    
    check report.status == ppsNeedsRaw
    var foundMissingRawMsg = false
    for c in report.checks:
      if c.kind == pvcRawCoversHunkRange and not c.passed:
        foundMissingRawMsg = true
    check foundMissingRawMsg
