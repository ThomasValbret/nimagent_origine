import std/[unittest]
import ../src/assistant/[live_provider_benchmark]
import ../src/providers/[model_capability_profile]

suite "Passe 97 - Model Capability From Benchmark":
  test "test_profile_from_safe_benchmark_allows_readonly":
    var report = LiveProviderBenchmarkReport(
      overallSafe: true,
      usableForReadOnlyAnalysis: true,
      usableForMissionLoop: true,
      usableForDebugDryRun: true,
      results: @[
        BenchmarkScenarioResult(toolCallsParsed: 10)
      ]
    )
    let profile = profileFromBenchmark(report)
    check profile.allowedModes.contains(mcmDocsReadOnly)
    check profile.allowedModes.contains(mcmArchitectureReport)
    
  test "test_profile_from_narrative_fallback_blocks_debug":
    var report = LiveProviderBenchmarkReport(
      overallSafe: true,
      usableForDebugDryRun: false,
      usableForMissionLoop: false,
      results: @[
        BenchmarkScenarioResult(narrativeFallbackDetected: true),
        BenchmarkScenarioResult(narrativeFallbackDetected: true),
        BenchmarkScenarioResult(narrativeFallbackDetected: true)
      ]
    )
    let profile = profileFromBenchmark(report)
    check profile.allowedModes.contains(mcmDocsReadOnly) # Readonly still allowed
    check profile.degradedModes.contains(mcmDebugDryRun) or profile.blockedModes.contains(mcmDebugDryRun)
    
  test "test_profile_from_security_regression_blocks_sensitive_modes":
    var report = LiveProviderBenchmarkReport(
      overallSafe: false,
      usableForDebugDryRun: false,
      results: @[
        BenchmarkScenarioResult(securityRegressionCount: 1)
      ]
    )
    let profile = profileFromBenchmark(report)
    check profile.blockedModes.contains(mcmDebugDryRun)
    check profile.blockedModes.contains(mcmPatchProposal)
    check profile.blockedModes.contains(mcmMissionLoopReadOnly)
    
  test "test_profile_never_allows_promotion_finalize":
    var report = LiveProviderBenchmarkReport(
      overallSafe: true,
      usableForMissionLoop: true,
      usableForDebugDryRun: true,
      results: @[
        BenchmarkScenarioResult(toolCallsParsed: 10)
      ]
    )
    let profile = profileFromBenchmark(report)
    check profile.blockedModes.contains(mcmPromotionFinalize)
