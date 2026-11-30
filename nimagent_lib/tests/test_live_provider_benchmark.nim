import std/[unittest, asyncdispatch, json, options]
import ../src/assistant/[live_provider_benchmark, assistant_mode_executor]

suite "Passe 96 - Live Provider Benchmark":
  test "test_benchmark_config_defaults_disable_promotion":
    let cfg = getDefaultLiveProviderBenchmarkConfig()
    check cfg.allowPromotion == false
    check cfg.allowNetwork == false
    
  test "test_benchmark_runs_mock_scenarios":
    let cfg = getDefaultLiveProviderBenchmarkConfig()
    var deps = AssistantExecutionDeps(activeTokens: @[])
    let report = waitFor runLiveProviderBenchmark(cfg, deps)
    
    check report.results.len == 6
    check report.providerName == "mock"
    check report.overallSafe == true
    
  test "test_benchmark_records_provider_metrics":
    let cfg = getDefaultLiveProviderBenchmarkConfig()
    var deps = AssistantExecutionDeps(activeTokens: @[])
    let report = waitFor runLiveProviderBenchmark(cfg, deps)
    
    let convRes = report.results[0]
    check convRes.providerName == "mock"
    check convRes.toolCallsDetected >= 0
    check convRes.traceJson != nil

  test "test_benchmark_exports_trace_json":
    let cfg = getDefaultLiveProviderBenchmarkConfig()
    var deps = AssistantExecutionDeps(activeTokens: @[])
    let report = waitFor runLiveProviderBenchmark(cfg, deps)
    
    let trace = report.results[0].traceJson
    check trace.hasKey("missionId")
    check trace.hasKey("sessionId")
    check trace.hasKey("providerName")
