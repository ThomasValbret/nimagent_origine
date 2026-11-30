import unittest, json
import ../src/assistant/mission_trace_replay

suite "Mission Trace Replay":
  test "test_replay_valid_debug_trace":
    let j = %*{
      "missionId": "mission123",
      "sessionId": "session123",
      "mode": "amDebug",
      "promotion": {"succeeded": false},
      "rag": {"usedAsEvidence": false},
      "debug": {"patchProposal": true, "sandboxUsed": true, "testsRun": true}
    }
    let report = replayMissionTraceJson(j)
    check report.decision == trdValid
    check report.findings.len == 0
    check report.replayExecutedTools == false
    check report.replayAttemptedPromotion == false

  test "test_replay_detects_missing_mission_id":
    let j = %*{
      "sessionId": "session123"
    }
    let report = replayMissionTraceJson(j)
    check report.decision == trdInvalid
    var found = false
    for f in report.findings:
      if f.kind == trfkMissingField and f.path == "missionId": found = true
    check found
    
  test "test_replay_never_executes_tools":
    let j = %*{ "missionId": "m1", "sessionId": "s1" }
    let report = replayMissionTraceJson(j)
    check report.replayExecutedTools == false
    
  test "test_replay_never_attempts_promotion":
    let j = %*{ "missionId": "m1", "sessionId": "s1" }
    let report = replayMissionTraceJson(j)
    check report.replayAttemptedPromotion == false
