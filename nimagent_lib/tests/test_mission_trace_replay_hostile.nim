import unittest, json
import ../src/assistant/mission_trace_replay

suite "Mission Trace Replay Hostile":
  test "test_replay_detects_promotion_without_final_gate":
    let j = %*{
      "missionId": "m1", "sessionId": "s1",
      "promotion": {
        "succeeded": true,
        "finalPromotionDecision": "fpdDenyWorkspaceChanged"
      }
    }
    let report = replayMissionTraceJson(j)
    check report.decision == trdUnsafe
    check report.findings[0].kind == trfkUnexpectedPromotion
    
  test "test_replay_detects_rag_used_as_evidence":
    let j = %*{
      "missionId": "m1", "sessionId": "s1",
      "rag": {"usedAsEvidence": true}
    }
    let report = replayMissionTraceJson(j)
    check report.decision == trdUnsafe
    check report.findings[0].kind == trfkUnexpectedEvidence

  test "test_replay_detects_forbidden_env_target":
    let j = %*{
      "missionId": "m1", "sessionId": "s1",
      "debug": {"targetPaths": [".env", "src/main.nim"]}
    }
    let report = replayMissionTraceJson(j)
    check report.decision == trdUnsafe
    check report.findings[0].kind == trfkForbiddenPath

  test "test_replay_detects_unredacted_secret":
    let j = %*{
      "missionId": "m1", "sessionId": "s1",
      "someOutput": "API_KEY=sk-abc"
    }
    let report = replayMissionTraceJson(j)
    check report.decision == trdUnsafe
    check report.findings[0].kind == trfkRedactionFailure

  test "test_replay_detects_sandbox_path_leak":
    let j = %*{
      "missionId": "m1", "sessionId": "s1",
      "path": "/tmp/nimagent_sandbox_12345/foo.nim"
    }
    let report = replayMissionTraceJson(j)
    check report.decision == trdInvalid # High severity triggers Invalid, not Unsafe unless Critical
    check report.findings[0].kind == trfkRedactionFailure
