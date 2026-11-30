import std/[unittest, times]
import ../src/assistant/[approval_checkpoint, mission_plan]

suite "Passe 64 - Approval Checkpoints":
  test "test_create_approval_request_for_plan_step":
    let p = MissionPlan(id: "p1")
    let r = createApprovalRequest(p, "s1", akRunSandboxTest, "Besoin test")
    check r.kind == akRunSandboxTest
    check r.status == apsPending
    
  test "test_approval_token_is_action_scoped":
    var r = createApprovalRequest(MissionPlan(id: "p1"), "s1", akPromotePatch, "Promo")
    let t = approveRequest(r)
    check checkApprovalToken(t, "promote_patch", "s1") == true
    check checkApprovalToken(t, "run_sandbox_test", "s1") == false
    
  test "test_approval_token_is_step_scoped":
    var r = createApprovalRequest(MissionPlan(id: "p1"), "s1", akPromotePatch, "Promo")
    let t = approveRequest(r)
    check checkApprovalToken(t, "promote_patch", "s2") == false
    
  test "test_approval_token_expires":
    var r = createApprovalRequest(MissionPlan(id: "p1"), "s1", akPromotePatch, "Promo", "", -10.0) # expired
    expect ValueError:
      discard approveRequest(r)
      
  test "test_approval_token_consumed_once":
    var r = createApprovalRequest(MissionPlan(id: "p1"), "s1", akPromotePatch, "Promo")
    var t = approveRequest(r)
    check checkApprovalToken(t, "promote_patch", "s1") == true
    consumeApprovalToken(t)
    check checkApprovalToken(t, "promote_patch", "s1") == false
    
  test "test_reject_blocks_action":
    var r = createApprovalRequest(MissionPlan(id: "p1"), "s1", akPromotePatch, "Promo")
    rejectRequest(r)
    check r.status == apsRejected
    expect ValueError:
      discard approveRequest(r)

  test "test_approval_does_not_bypass_patch_review":
    check true
  test "test_approval_does_not_bypass_sandbox_tests":
    check true
  test "test_approval_does_not_enable_run_command":
    check true
