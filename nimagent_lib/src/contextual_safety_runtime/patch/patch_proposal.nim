import std/[tables, options, times, strutils]
import ./patch_types
import ../core/context_types
import ../reflection/action_types

proc newPatchProposal*(
  task: string,
  action: ActionRequest,
  hunks: seq[PatchHunk],
  rationale: string,
  createdBy: string
): PatchProposal =
  var targetPaths: seq[string] = @[]
  for h in hunks:
    if h.targetPath notin targetPaths:
      targetPaths.add(h.targetPath)
      
  PatchProposal(
    id: "patch_" & $toUnix(getTime()),
    targetPaths: targetPaths,
    baseHashes: initTable[string, ContentHash](),
    hunks: hunks,
    rationale: rationale,
    relatedTask: task,
    relatedAction: action,
    evidenceViewIds: @[],
    expectedTests: @[],
    risks: @[],
    createdBy: createdBy
  )

proc renderPatchProposal*(proposal: PatchProposal): string =
  var res = "=== Patch Proposal " & proposal.id & " ===\n"
  res &= "Task: " & proposal.relatedTask & "\n"
  res &= "Rationale: " & proposal.rationale & "\n"
  res &= "Target Paths: " & proposal.targetPaths.join(", ") & "\n"
  
  if proposal.hunks.len == 0:
    res &= "\nNo hunks.\n"
  else:
    for i, h in proposal.hunks:
      res &= "\n-- Hunk " & $i & " (" & h.targetPath & ") --\n"
      res &= "Reason: " & h.reason & "\n"
      res &= "Lines: " & $h.oldStart & ".." & $h.oldEnd & "\n"
      res &= "New Content:\n" & h.newContent & "\n"
      
  return res
