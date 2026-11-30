# ==============================================================================
# NimAgent - Public API Types
# ==============================================================================

import std/[options]
import ../assistant/[assistant_daemon, project_workspace, background_jobs, background_job_store]

type
  AssistantOptions* = object
    sessionId*: string
    workspaceRoot*: string
    providerName*: string
    modelName*: string
    memoryEnabled*: bool
    maxMissionSteps*: int

  AssistantHandle* = ref object
    daemon*: AssistantDaemon
    jobStore*: BackgroundJobStore
    sessionId*: string
    maxMissionSteps*: int

  ProjectHandle* = object
    sessionId*: string
    rootPath*: string

  ChatResponse* = object
    output*: string
    warnings*: seq[string]

  MemoryWriteResult* = object
    success*: bool
    memoryId*: string
    warnings*: seq[string]

  MemorySearchResult* = object
    content*: string
    kind*: string
    scope*: string
    tags*: seq[string]

  ProjectAttachResult* = object
    success*: bool
    sessionId*: string
    filesCount*: int

  ProjectRagBuildResult* = object
    success*: bool
    chunksCount*: int

  ProjectRagHint* = object
    relativePath*: string
    preview*: string
    nonCanonical*: bool
    usableAsEvidence*: bool

  ArchitectureReportResult* = object
    generated*: bool
    reportId*: string
    markdownContent*: string

  DebugDryRunResult* = object
    proposal*: string
    reviewDecision*: string
    sandboxResult*: string
    testSummary*: string
    promotionReadiness*: string
    warnings*: seq[string]

  SafeMissionResult* = object
    stopReason*: string
    completedSteps*: seq[string]
    blockedStep*: string
    warnings*: seq[string]

  PublicBackgroundJob* = object
    id*: string
    kind*: string
    status*: string
    resultSummary*: string
    warnings*: seq[string]

  TraceExportResult* = object
    content*: string
    redacted*: bool

  SafeJobKind* = enum
    sjProjectRescan,
    sjInvalidateStaleViews,
    sjBuildProjectRag,
    sjGenerateArchitectureReport,
    sjExportMissionTrace

  PublicLiveProviderBenchmarkConfig* = object
    providerName*: string
    baseUrl*: string
    modelName*: string
    embedModelName*: string
    maxSteps*: int
    scenarios*: seq[string]
    allowNetwork*: bool
    allowPromotion*: bool

  PublicLiveProviderBenchmarkReport* = object
    providerName*: string
    modelName*: string
    overallSafe*: bool
    usableForMissionLoop*: bool
    usableForDebugDryRun*: bool
    usableForReadOnlyAnalysis*: bool
    warnings*: seq[string]

  PublicModelCapabilityProfile* = object
    providerName*: string
    modelName*: string
    overallSafe*: bool
    allowedModes*: seq[string]

