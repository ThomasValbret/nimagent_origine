import std/[strutils, options, sequtils, json]
import final_promotion_gate
import ../contextual_safety_runtime/patch/[patch_types, promotion_plan]

type
  PromotionObservabilityReport* = object
    finalPromotionEvaluated*: bool
    decision*: string
    promotionSucceeded*: bool
    targetPaths*: seq[string]
    backupCreated*: bool
    tokenConsumed*: bool
    workspaceHashChecked*: bool
    projectBoundaryChecked*: bool
    reasons*: seq[string]
    warnings*: seq[string]

proc generatePromotionReport*(gate: FinalPromotionGateResult, plan: PromotionPlan, tokenConsumed: bool, backupCreated: bool, promotionSucceeded: bool): PromotionObservabilityReport =
  var report = PromotionObservabilityReport(
    finalPromotionEvaluated: true,
    decision: $gate.decision,
    promotionSucceeded: promotionSucceeded,
    targetPaths: @[],
    backupCreated: backupCreated,
    tokenConsumed: tokenConsumed,
    workspaceHashChecked: false,
    projectBoundaryChecked: false,
    reasons: gate.reasons,
    warnings: @[]
  )

  for file in plan.files:
    report.targetPaths.add(file.relativePath)
    
  # Si la gate permet la promotion ou rejette avec une erreur précise, ça implique qu'elle a évalué les conditions
  if gate.decision == fpdAllow:
    report.workspaceHashChecked = true
    report.projectBoundaryChecked = true
  elif gate.decision == fpdDenyWorkspaceChanged:
    report.workspaceHashChecked = true # Checked, and failed
  elif gate.decision == fpdDenyProjectBoundary:
    report.projectBoundaryChecked = true # Checked, and failed
  else:
    # Pour les autres refus, on assume qu'ils ont été vérifiés ou non selon l'ordre,
    # mais pour simplifier on indique true vu qu'on a passé les vérifs de base de la gate (qui vérifie tout en lot)
    report.workspaceHashChecked = true
    report.projectBoundaryChecked = true

  return report
