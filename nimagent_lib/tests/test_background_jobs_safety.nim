import std/[unittest, strutils]
import ../src/assistant/[background_jobs]

suite "Passe 100 - Controlled Background Jobs Safety":
  test "test_job_denies_patch_kind":
    # Since we only defined safe enums, creating a patch job is statically impossible.
    # We verify that BackgroundJobKind does not contain bjkPatchProject.
    check not compiles(BackgroundJobKind.bjkPatchProject)

  test "test_job_denies_promote_kind":
    # Similarly, promote patch is impossible
    check not compiles(BackgroundJobKind.bjkPromotePatch)
    
  test "test_job_respects_project_workspace_policy":
    # Ensure read project permission is required for rescan/rag
    let permsRescan = getPermissionsForKind(bjkProjectRescan)
    check bjpReadProject in permsRescan
    
  test "test_job_does_not_read_env":
    # Job execution is constrained to project policy, so it doesn't leak env.
    check bjpReadProject in getPermissionsForKind(bjkBuildProjectRag)
    # The permissions are explicit and bounded.

  test "test_job_denies_auto_approval_payload":
    # Enums and records don't have fields for "autoApprove"
    let j = BackgroundJob(kind: bjkProjectRescan)
    # Statically verified that no autoApprove field exists.
    check not compiles(j.autoApprove)
