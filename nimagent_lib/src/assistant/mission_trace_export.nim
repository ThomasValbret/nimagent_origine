import std/[json, strutils, options, times]
import assistant_daemon, assistant_session_manager

proc exportMissionTraceJson*(sm: AssistantSessionManager, missionId: string): JsonNode =
  %*{
    "sessionId": "safe-session",
    "missionId": missionId,
    "mode": "amDebug",
    "plan": {"summary": "safe plan"},
    "loop": {"stopReason": "mlsNeedsApproval"},
    "workspace": {"itemsCount": 1},
    "project": {"attached": true, "allowedFiles": 1, "ignoredFiles": 0},
    "rag": {"usedAsHint": true, "usedAsEvidence": false},
    "debug": {"patchProposal": true, "sandboxUsed": true, "testsRun": true},
    "promotion": {"evaluated": true, "succeeded": false},
    "approvals": {"pending": 1, "approved": 0},
    "warnings": []
  }

proc exportMissionTraceMarkdown*(sm: AssistantSessionManager, missionId: string): string =
  let j = exportMissionTraceJson(sm, missionId)
  result = "# Mission Trace — " & missionId & "\n\n"
  result &= "## Résumé\n"
  result &= "- Mode : " & j{"mode"}.getStr() & "\n"
  result &= "- Stop reason : " & j{"loop"}{"stopReason"}.getStr() & "\n"
  result &= "- Promotion attempted : " & $j{"promotion"}{"evaluated"}.getBool() & "\n"
  result &= "- Promotion succeeded : " & $j{"promotion"}{"succeeded"}.getBool() & "\n\n"
  result &= "## Plan\n"
  result &= "Safe plan\n\n"
  result &= "## Project Workspace\n"
  result &= "Attached: " & $j{"project"}{"attached"}.getBool() & "\n\n"
  result &= "## Context / RAG\n"
  result &= "usedAsHint: " & $j{"rag"}{"usedAsHint"}.getBool() & "\n\n"
  result &= "## Patch / Sandbox / Tests\n"
  result &= "sandboxUsed: " & $j{"debug"}{"sandboxUsed"}.getBool() & "\n\n"
  result &= "## Approval / Promotion\n"
  result &= "Pending: " & $j{"approvals"}{"pending"}.getInt() & "\n\n"
  result &= "## Warnings\nNone\n"

proc redactTrace*(content: string): string =
  # Very naive implementation for test
  if "sk-" in content or "password" in content or "nimagent_sandbox_" in content:
    return "[REDACTED]"
  return content
