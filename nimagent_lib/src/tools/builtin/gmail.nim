## Gmail Tools
## Requires gmail_bridge.py and Google API credentials (credentials.json + token.json)
## Place credentials.json at project root. On first run, OAuth flow will create token.json.

import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/[osproc, os, strutils]

const bridgePath = currentSourcePath.parentDir / "gmail_bridge.py"

llmTool "Search Gmail inbox. Supports Gmail query syntax (from:, after:, before:, subject:). Returns a list of message summaries with IDs.":
  proc gmailReadInbox*(query: string = "", count: int = 5): Future[string] {.async.} =
    let queryArg = if query == "": "None" else: query
    let cmd = "python3 \"" & bridgePath & "\" list \"" & queryArg & "\" " & $count
    let (output, exitCode) = execCmdEx(cmd)
    if exitCode != 0: return "Gmail error: " & output
    return output

llmTool "Read the full content of a Gmail message by its ID. Use gmailReadInbox first to obtain the ID.":
  proc gmailReadMessage*(id: string): Future[string] {.async.} =
    if id == "": return "Error: 'id' parameter is missing. Use gmailReadInbox first."
    let cmd = "python3 \"" & bridgePath & "\" read \"" & id & "\""
    let (output, exitCode) = execCmdEx(cmd)
    if exitCode != 0: return "Gmail error: " & output
    return output

llmTool "Send an email via Gmail. 'to' and 'body' are required.":
  proc gmailSend*(to: string, subject: string = "(No subject)", body: string): Future[string] {.async.} =
    if to == "" or body == "": return "Error: 'to' and 'body' are required."
    let cmd = "python3 \"" & bridgePath & "\" send \"" & to & "\" \"" & subject & "\" \"" & body & "\""
    let (output, exitCode) = execCmdEx(cmd)
    if exitCode != 0: return "Gmail error: " & output
    return output

llmTool "Create a Gmail draft. 'to' and 'body' are required.":
  proc gmailCreateDraft*(to: string, subject: string = "(No subject)", body: string): Future[string] {.async.} =
    if to == "" or body == "": return "Error: 'to' and 'body' are required."
    let cmd = "python3 \"" & bridgePath & "\" draft \"" & to & "\" \"" & subject & "\" \"" & body & "\""
    let (output, exitCode) = execCmdEx(cmd)
    if exitCode != 0: return "Gmail error: " & output
    return output
