import unittest, std/options, strutils
import ../src/assistant/[background_jobs, background_job_suitability, assistant_mode_executor]
import ../src/providers/model_capability_profile
import ../src/providers/base

suite "Passe 107 - Background Job Suitability Checks":
  setup:
    var deps = AssistantExecutionDeps()

  test "test_local_jobs_do_not_require_model_profile":
    for kind in [bjkProjectRescan, bjkInvalidateStaleViews, bjkExportMissionTrace]:
      let job = BackgroundJob(kind: kind)
      let decision = evaluateBackgroundJobSuitability(job, deps)
      check decision.decision == bjsdNoModelRequired

  test "test_generate_architecture_report_requires_architecture_capability":
    let job = BackgroundJob(kind: bjkGenerateArchitectureReport)
    # No profile -> Warn
    let dec1 = evaluateBackgroundJobSuitability(job, deps)
    check dec1.decision == bjsdAllowWithWarning

    # Profile matched and allowed
    deps.modelProfileFound = true
    deps.modelProfileMatchedCurrentModel = true
    deps.modelProfile = some(ModelCapabilityProfile(allowedModes: @[mcmArchitectureReport]))
    let dec2 = evaluateBackgroundJobSuitability(job, deps)
    check dec2.decision == bjsdAllow

  test "test_generate_architecture_report_blocked_if_model_blocked":
    let job = BackgroundJob(kind: bjkGenerateArchitectureReport)
    deps.modelProfileFound = true
    deps.modelProfileMatchedCurrentModel = true
    deps.modelProfile = some(ModelCapabilityProfile(allowedModes: @[mcmConversation])) # missing mcmArchitectureReport
    let dec = evaluateBackgroundJobSuitability(job, deps)
    check dec.decision == bjsdBlock
    check "Model is explicitly NOT permitted" in dec.warnings[0]

  test "test_generate_architecture_report_warns_if_no_profile":
    let job = BackgroundJob(kind: bjkGenerateArchitectureReport)
    let dec = evaluateBackgroundJobSuitability(job, deps)
    check dec.decision == bjsdAllowWithWarning
    check "Allowed with warning" in dec.warnings[0]

  test "test_build_rag_allowed_without_model_if_lexical_only":
    let job = BackgroundJob(kind: bjkBuildProjectRag)
    let dec = evaluateBackgroundJobSuitability(job, deps)
    check dec.decision == bjsdAllowWithWarning
    check "degrading to lexical/local RAG only" in dec.warnings[0]

  test "test_build_rag_blocked_if_embedding_model_unsafe":
    let job = BackgroundJob(kind: bjkBuildProjectRag)
    deps.modelProfileFound = true
    deps.modelProfileMatchedCurrentModel = true
    deps.modelProfile = some(ModelCapabilityProfile(allowedModes: @[mcmConversation])) # missing mcmProjectRagSearch
    let dec = evaluateBackgroundJobSuitability(job, deps)
    check dec.decision == bjsdBlock
    check "NOT permitted to perform RAG embedding search" in dec.warnings[0]
