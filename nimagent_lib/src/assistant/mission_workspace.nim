import std/[tables, strutils, times, sequtils]

type
  WorkspaceItemKind* = enum
    wikSource,
    wikContextView,
    wikNote,
    wikDraft,
    wikDecision,
    wikMemoryCandidate,
    wikSubAgentResult,
    wikAudit,
    wikArtifact,
    wikMissionPlan,
    wikWarning

  WorkspacePermission* = enum
    wpRead,
    wpWriteNote,
    wpWriteArtifact,
    wpPatchProposal,
    wpSandbox,
    wpPromote

  WorkspaceItem* = object
    id*: string
    kind*: WorkspaceItemKind
    title*: string
    content*: string
    sourcePath*: string
    createdAt*: string
    metadata*: Table[string, string]

  MissionWorkspace* = object
    missionId*: string
    rootPath*: string
    items*: seq[WorkspaceItem]
    permissions*: set[WorkspacePermission]
    warnings*: seq[string]

proc initMissionWorkspace*(
  missionId: string,
  rootPath: string,
  permissions: set[WorkspacePermission]
): MissionWorkspace =
  MissionWorkspace(
    missionId: missionId,
    rootPath: rootPath,
    items: @[],
    permissions: permissions,
    warnings: @[]
  )

proc addWorkspaceItem*(
  ws: var MissionWorkspace,
  item: WorkspaceItem
): string =
  # Enforce basic permission checks
  if item.kind in {wikNote, wikDraft, wikDecision} and wpWriteNote notin ws.permissions:
    ws.warnings.add("Tentative d'ajout d'une note bloquée par permission: " & item.title)
    return ""
  
  if item.kind == wikArtifact and wpWriteArtifact notin ws.permissions:
    ws.warnings.add("Tentative d'ajout d'un artefact bloquée par permission: " & item.title)
    return ""
    
  # Enforce structural boundaries
  if item.kind == wikContextView and wpRead notin ws.permissions:
    ws.warnings.add("Tentative d'ajout d'une vue de contexte bloquée (read only): " & item.title)
    return ""

  var newItem = item
  if newItem.createdAt == "":
    newItem.createdAt = $now()
    
  if newItem.id == "":
    newItem.id = "wi_" & $ws.items.len & "_" & $getTime().toUnix()
    
  ws.items.add(newItem)
  return newItem.id

proc getWorkspaceItemsByKind*(
  ws: MissionWorkspace,
  kind: WorkspaceItemKind
): seq[WorkspaceItem] =
  ws.items.filterIt(it.kind == kind)

proc renderWorkspaceSummary*(
  ws: MissionWorkspace
): string =
  var summary = "Mission Workspace [" & ws.missionId & "]\n"
  summary &= "Root: " & ws.rootPath & "\n"
  
  let sources = ws.getWorkspaceItemsByKind(wikSource)
  let views = ws.getWorkspaceItemsByKind(wikContextView)
  let notes = ws.getWorkspaceItemsByKind(wikNote)
  let decisions = ws.getWorkspaceItemsByKind(wikDecision)
  let subs = ws.getWorkspaceItemsByKind(wikSubAgentResult)
  let artifacts = ws.getWorkspaceItemsByKind(wikArtifact)
  let memories = ws.getWorkspaceItemsByKind(wikMemoryCandidate)
  
  summary &= "\n-- Résumé --\n"
  summary &= "- Sources & Vues lues: " & $(sources.len + views.len) & "\n"
  summary &= "- Notes & Décisions: " & $(notes.len + decisions.len) & "\n"
  summary &= "- Artefacts: " & $artifacts.len & "\n"
  summary &= "- Sous-agents impliqués: " & $subs.len & "\n"
  summary &= "- Mémoires candidates: " & $memories.len & "\n"
  
  if ws.warnings.len > 0:
    summary &= "\n-- Avertissements --\n"
    for w in ws.warnings:
      summary &= "- " & w & "\n"
      
  return summary
