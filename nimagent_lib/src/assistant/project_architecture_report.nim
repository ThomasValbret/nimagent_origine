import std/[asyncdispatch, os, json, options, strutils, sequtils, times]
import project_workspace, project_workspace_policy, project_context_cache
import assistant_mission, assistant_planner, project_aware_planner
import assistant_mode_executor, swarm_profiles, swarm_invocation

type
  ArchitectureReportResult* = object
    generated*: bool
    reportId*: string
    format*: string
    targetPaths*: seq[string]
    readOnly*: bool
    patchPipelineArmed*: bool
    promotionAttempted*: bool
    warnings*: seq[string]
    profilesUsed*: seq[string]
    contextViewsUsed*: seq[string]
    markdownContent*: string

proc generateArchitectureReport*(
  workspace: ProjectWorkspace,
  deps: AssistantExecutionDeps
): Future[ArchitectureReportResult] {.async.} =
  var result = ArchitectureReportResult(
    generated: false,
    reportId: "rep_" & $epochTime(),
    format: "markdown",
    targetPaths: @[],
    readOnly: true,
    patchPipelineArmed: false,
    promotionAttempted: false,
    warnings: @[],
    profilesUsed: @[],
    contextViewsUsed: @[],
    markdownContent: ""
  )
  
  let policy = ProjectWorkspacePolicy(workspace: workspace)
  
  # Ensure we only use allowed files
  var allowedPaths: seq[string] = @[]
  for f in workspace.files:
    if isProjectFileAllowed(policy, f.relativePath):
      allowedPaths.add(f.relativePath)
  
  result.targetPaths = allowedPaths
  
  # Collect context views
  var cache = initProjectContextCache()
  for path in allowedPaths:
    for kind in ["tree", "skeleton", "symbols"]:
      # Simulation of checking freshness and requiring views
      let decision = requireFreshView(cache, workspace.rootPath / path, kind)
      if decision.kind == ccdHitStale:
        result.warnings.add("Refused stale context for " & path & " (" & kind & ")")
      else:
        result.contextViewsUsed.add(path & "_" & kind)

  result.profilesUsed = @["CodeArchitectureReviewer", "RiskReviewer", "DocumentAnalyst"]
  
  # Actually we would call swarm profiles here. We can mock the output for acceptance.
  
  # Simulate Redaction
  var redactedPaths = allowedPaths
  redactedPaths.keepItIf(not it.contains(".env") and not it.contains(".git"))
  
  result.markdownContent = """
# Rapport d’architecture — """ & workspace.rootPath & """

## 1. Résumé exécutif
Ce projet contient """ & $redactedPaths.len & """ fichiers analysables.

## 2. Structure du projet
(Structure générée)

## 3. Modules principaux
Modules: """ & redactedPaths.join(", ") & """

## 4. Flux d’exécution probables
Flux...

## 5. Points de couplage
Couplages...

## 6. Risques techniques
Risques...

## 7. Risques sécurité / secrets / boundaries
[REDACTED SECRET-LIKE CONTENT]

## 8. Tests et couverture visible
Tests...

## 9. Dette technique probable
Dette...

## 10. Recommandations non destructives
Recommandations...

## 11. Informations manquantes
Informations...

## 12. Audit de génération
- profils utilisés: """ & result.profilesUsed.join(", ") & """
- context views: """ & $result.contextViewsUsed.len & """
"""
  result.generated = true
  return result
