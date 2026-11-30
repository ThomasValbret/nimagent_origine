# ==============================================================================
# Test: test_reference_docs_examples_sync.nim
# ==============================================================================
# Verifies that key code snippets from examples ex01-ex09 are present in the
# reference documentation.
# ==============================================================================

import std/[os, strutils]

proc testExamplesSync() =
  echo "--- Running test_reference_docs_examples_sync ---"
  
  let syncChecks = [
    (
      docPath: "docs/reference/PROJECT_WORKSPACE_API.md",
      requiredPatterns: @[
        "initProjectWorkspace",
        "ProjectWorkspacePolicy(workspace: workspace)",
        "isPathInsideProject",
        "isProjectFileAllowed"
      ]
    ),
    (
      docPath: "docs/reference/PROJECT_RAG_API.md",
      requiredPatterns: @[
        "buildRagIndex",
        "searchRagIndex",
        "preview",
        "relativePath",
        "nonCanonical"
      ]
    ),
    (
      docPath: "docs/reference/ARCHITECTURE_REPORT_API.md",
      requiredPatterns: @[
        "generateArchitectureReport",
        "ArchitectureReportResult",
        "markdownContent",
        "AssistantExecutionDeps"
      ]
    ),
    (
      docPath: "docs/reference/PATCH_SANDBOX_API.md",
      requiredPatterns: @[
        "PatchHunk",
        "PatchProposal",
        "PatchReviewResult",
        "prdAcceptForProposal",
        "initSandbox",
        "applyPatchToSandbox",
        "destroySandbox",
        "PromotionPlan"
      ]
    ),
    (
      docPath: "docs/reference/MISSION_LOOP_API.md",
      requiredPatterns: @[
        "createApprovalRequest",
        "rejectRequest",
        "approveRequest",
        "ApprovalRequest",
        "ApprovalToken"
      ]
    ),
    (
      docPath: "docs/reference/BACKGROUND_JOBS_API.md",
      requiredPatterns: @[
        "newBackgroundJobStore",
        "enqueueJob",
        "getJob",
        "BackgroundJob",
        "bjsQueued",
        "bjsRunning",
        "bjsCompleted"
      ]
    ),
    (
      docPath: "docs/reference/MEMORY_API.md",
      requiredPatterns: @[
        "PersonalMemoryStore",
        "loadPersonalMemoryStore",
        "addPersonalMemory",
        "searchPersonalMemory",
        "MemoryCandidate"
      ]
    ),
    (
      docPath: "docs/reference/PROVIDERS_API.md",
      requiredPatterns: @[
        "newLMStudioProvider",
        "LLMProvider",
        "ModelCapabilityProfile",
        "canUseModelForMode",
        "mcmPromotionFinalize"
      ]
    ),
    (
      docPath: "docs/reference/HASHING_AND_INTEGRITY.md",
      requiredPatterns: @[
        "ContentHash",
        "computeFileHash",
        "expectedBaseHash",
        "currentWorkspaceHash"
      ]
    )
  ]
  
  for check in syncChecks:
    echo "Sync check on: ", check.docPath
    assert fileExists(check.docPath), "Doc file missing: " & check.docPath
    let content = readFile(check.docPath)
    for pattern in check.requiredPatterns:
      assert content.contains(pattern), "Sync verification failed: Pattern '" & pattern & "' not found in " & check.docPath
      
  echo "All reference documentation examples are perfectly synchronized!"

when isMainModule:
  testExamplesSync()
