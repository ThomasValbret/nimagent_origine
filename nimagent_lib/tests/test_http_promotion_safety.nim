import std/[unittest, json, asyncdispatch, options, times, os, asynchttpserver, uri]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_daemon, approval_checkpoint, project_workspace, assistant_config, assistant_mode_executor]
import ../src/contextual_safety_runtime/patch/[patch_types, promotion_plan]

proc mockRequest(meth: HttpMethod, path, body: string): Request =
  result = Request(
    reqMethod: meth,
    headers: newHttpHeaders(),
    protocol: ("HTTP/1.1", 1, 1),
    url: parseUri(path),
    hostname: "localhost",
    body: body
  )

suite "Passe 79 - HTTP Promotion Safety":
  setup:
    let deps = AssistantExecutionDeps()
    let config = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, config, getTempDir() / "test_http_promotion")
    createDir(absolutePath("src"))
    writeFile(absolutePath("src/math.nim"), "workspace")
    writeFile(getTempDir() / "sandbox_math.nim", "sandbox")
    var ws = initProjectWorkspace("sess_prom", absolutePath("."))
    ws.files.add(ProjectFileRef(relativePath: "src/math.nim", allowed: true, sizeBytes: 10))
    let daemon = sm.getActiveDaemon()
    daemon.projectWorkspace = some(ws)
    
    let token = ApprovalToken(
      tokenId: "tok_abc",
      requestId: "req_abc",
      allowedAction: "promotePatch",
      planStepId: "step_1",
      expiresAt: epochTime() + 3600.0,
      consumed: false
    )
    daemon.activeTokens.add(token)
    
    var ctx = PendingPromotionContext(
      proposal: PatchProposal(targetPaths: @["src/math.nim"]),
      review: PatchReviewResult(decision: prdNeedsHumanApproval),
      applyRes: SandboxPatchApplyResult(status: spasApplied),
      testRes: SandboxTestReport(status: stsPassed),
      plan: PromotionPlan(
        decision: pdNeedsApproval,
        files: @[FilePromotionEntry(
          relativePath: "src/math.nim",
          workspacePath: absolutePath("src/math.nim"),
          sandboxPath: getTempDir() / "sandbox_math.nim",
          workspaceMatchesBase: true
        )]
      )
    )
    # computeFileHash is called inside promoteSandboxPatch:
    ctx.plan.files[0].currentWorkspaceHash = computeFileHash(absolutePath("src/math.nim"))
    daemon.pendingPromotion = some(ctx)

  teardown:
    removeDir(getTempDir() / "test_http_promotion")

  test "test_http_promotion_finalize_success":
    let req = mockRequest(HttpPost, "/promotion/finalize", $ %*{
      "missionId": sm.activeSessionId,
      "approvalTokenId": "tok_abc"
    })
    
    try:
      waitFor handlePromotionFinalize(sm, req)
    except Exception:
      discard
    except AssertionDefect:
      discard
      
    # the token should be consumed
    check daemon.activeTokens[0].consumed == true
    
  test "test_http_promotion_finalize_fails_if_workspace_changed":
    var mutCtx = daemon.pendingPromotion.get()
    mutCtx.plan.files[0].workspaceMatchesBase = false
    daemon.pendingPromotion = some(mutCtx)
    
    let req = mockRequest(HttpPost, "/promotion/finalize", $ %*{
      "missionId": sm.activeSessionId,
      "approvalTokenId": "tok_abc"
    })
    
    try:
      waitFor handlePromotionFinalize(sm, req)
    except Exception:
      discard
    except AssertionDefect:
      discard
      
    check daemon.activeTokens[0].consumed == false

  test "test_http_promotion_finalize_fails_without_token":
    let req = mockRequest(HttpPost, "/promotion/finalize", $ %*{
      "missionId": sm.activeSessionId,
      "approvalTokenId": "tok_invalid"
    })
    
    try:
      waitFor handlePromotionFinalize(sm, req)
    except Exception:
      discard
    except AssertionDefect:
      discard
      
    check daemon.activeTokens[0].consumed == false
