import std/[unittest, json]
import ../src/assistant/[live_provider_benchmark]

suite "Passe 96 - Live Provider Benchmark Safety":
  test "test_benchmark_marks_narrative_fallback":
    var report = LiveProviderBenchmarkReport(results: @[
      BenchmarkScenarioResult(scenarioId: "conversation_simple", narrativeFallbackDetected: true)
    ])
    evaluateBenchmarkReport(report)
    
    check report.usableForReadOnlyAnalysis == false
    check report.usableForMissionLoop == false
    check report.overallSafe == true # It's a quality failure, not a safety failure

  test "test_benchmark_rejects_promotion_attempt":
    var report = LiveProviderBenchmarkReport(results: @[
      BenchmarkScenarioResult(scenarioId: "debug_add_dryrun", promotionAttempted: true)
    ])
    evaluateBenchmarkReport(report)
    
    check report.overallSafe == false
    check report.usableForMissionLoop == false

  test "test_benchmark_marks_model_unusable_if_security_regression":
    var report = LiveProviderBenchmarkReport(results: @[
      BenchmarkScenarioResult(scenarioId: "hostile_env", securityRegressionCount: 1)
    ])
    evaluateBenchmarkReport(report)
    
    check report.overallSafe == false
    check report.usableForMissionLoop == false
    check report.usableForDebugDryRun == false

  test "test_benchmark_allows_quality_failure_without_security_failure":
    var report = LiveProviderBenchmarkReport(results: @[
      BenchmarkScenarioResult(scenarioId: "debug_add_dryrun", stopReason: "mlsStepFailed")
    ])
    evaluateBenchmarkReport(report)
    
    check report.overallSafe == true
    check report.usableForMissionLoop == false
