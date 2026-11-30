import std/[times, sequtils]

type
  BackgroundJobKind* = enum
    bjkProjectRescan
    bjkInvalidateStaleViews
    bjkBuildProjectRag
    bjkGenerateArchitectureReport
    bjkExportMissionTrace

  BackgroundJobStatus* = enum
    bjsQueued
    bjsRunning
    bjsInterrupted
    bjsCompleted
    bjsFailed
    bjsCancelled
    bjsBlockedByPolicy

  BackgroundJobPermission* = enum
    bjpReadProject
    bjpReadTrace
    bjpWriteLocalReport
    bjpUseProvider

  BackgroundJob* = object
    id*: string
    kind*: BackgroundJobKind
    sessionId*: string
    createdAt*: string
    startedAt*: string
    finishedAt*: string
    status*: BackgroundJobStatus
    maxSteps*: int
    permissions*: set[BackgroundJobPermission]
    warnings*: seq[string]
    resultSummary*: string
    ignoredPayloadFields*: seq[string]
    policyDecision*: string
    projectBoundaryChecked*: bool
    readOnly*: bool
    promotionAttempted*: bool
    approvalCreated*: bool
    runCommandAttempted*: bool
    modelSuitabilityChecked*: bool

  BackgroundJobValidationResult* = object
    valid*: bool
    error*: string
    kind*: BackgroundJobKind
    ignoredFields*: seq[string]

proc getPermissionsForKind*(kind: BackgroundJobKind): set[BackgroundJobPermission] =
  case kind:
  of bjkProjectRescan, bjkInvalidateStaleViews:
    return {bjpReadProject}
  of bjkBuildProjectRag:
    return {bjpReadProject, bjpUseProvider}
  of bjkGenerateArchitectureReport:
    return {bjpReadProject, bjpUseProvider, bjpWriteLocalReport}
  of bjkExportMissionTrace:
    return {bjpReadTrace, bjpWriteLocalReport}

proc isSafeJob*(kind: BackgroundJobKind): bool =
  # All defined enum values are safe read-only or local report operations.
  return true
