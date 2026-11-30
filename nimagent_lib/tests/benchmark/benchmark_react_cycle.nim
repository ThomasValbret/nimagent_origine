## benchmark_react_cycle.nim
## ==========================
## Mesure la latence d'un cycle ReAct complet (M1-M7)
## avec un mock provider (sans appel LLM réel).
##
## Usage : nim c -r tests/benchmark/benchmark_react_cycle.nim
##
## Métriques produites :
##   - Latence médiane par cycle (ms)
##   - Latence minimale / maximale
##   - Écart-type de la latence
##   - Throughput (cycles/sec)

import std/[times, math, strformat, algorithm, os, sequtils, json]
import "../../src/cognitive_harness/orchestrator"
import "../../src/reflexive/harness_types"

# ─── Configuration ───

const
  WARMUP_CYCLES  = 50   ## Cycles de chauffe (ignorés)
  BENCH_CYCLES   = 500  ## Cycles mesurés
  STATE_DIM      = 64   ## Dimension du réservoir M2

# ─── Helpers statistiques ───

proc median(vals: seq[float64]): float64 =
  let sorted = vals.sorted()
  let n = sorted.len
  if n mod 2 == 0:
    (sorted[n div 2 - 1] + sorted[n div 2]) / 2.0
  else:
    sorted[n div 2]

proc stddev(vals: seq[float64]): float64 =
  let n = vals.len.float64
  var total = 0.0
  for v in vals: total += v
  let mu = total / n
  var variance = 0.0
  for v in vals: variance += (v - mu) * (v - mu)
  sqrt(variance / n)

proc pctile(vals: seq[float64]; p: float): float64 =
  let sorted = vals.sorted()
  let idx = clamp(int(p * sorted.len.float), 0, sorted.len - 1)
  sorted[idx]

# ─── Mock observation ───

proc mockObs(i: int): Observation =
  result = initObservation(otPerceptual, "benchmark", %*{"i": i})
  result.salience = 0.5
  result.actual   = float32(i mod 10) / 10.0
  result.predicted = result.actual * 0.9
  result.position_x = float32(cos(float(i) * 0.1))
  result.position_y = float32(sin(float(i) * 0.1))

# ─── Benchmark principal ───

proc runBenchmark() =
  echo "=== Benchmark : Cycle ReAct M1-M7 ==="
  echo fmt"  Warmup     : {WARMUP_CYCLES} cycles"
  echo fmt"  Mesures    : {BENCH_CYCLES} cycles"
  echo fmt"  State dim  : {STATE_DIM}"
  echo ""

  var h = newHarnessOrchestrator("bench-agent", state_dim = STATE_DIM)

  # Phase de chauffe (JIT + caches)
  for i in 0..<WARMUP_CYCLES:
    discard h.executeCycle(mockObs(i))
  echo "  [Warmup terminé]"

  # Phase de mesure
  var latencies: seq[float64] = @[]
  let benchStart = epochTime()

  for i in 0..<BENCH_CYCLES:
    let t0 = epochTime()
    discard h.executeCycle(mockObs(i))
    let dt = (epochTime() - t0) * 1000.0  # ms
    latencies.add(dt)

  let totalElapsed = (epochTime() - benchStart) * 1000.0
  let throughput   = BENCH_CYCLES.float64 / (totalElapsed / 1000.0)

  # Statistiques
  var lat_min = latencies[0]
  var lat_max = latencies[0]
  var lat_sum = 0.0
  for v in latencies:
    if v < lat_min: lat_min = v
    if v > lat_max: lat_max = v
    lat_sum += v
  let lat_mean = lat_sum / latencies.len.float64
  let lat_med  = median(latencies)
  let lat_std  = stddev(latencies)
  let lat_p95  = pctile(latencies, 0.95)
  let lat_p99  = pctile(latencies, 0.99)

  echo ""
  echo "=== Résultats ==="
  echo fmt"  Min         : {lat_min:.3f} ms"
  echo fmt"  Médiane     : {lat_med:.3f} ms"
  echo fmt"  Moyenne     : {lat_mean:.3f} ms"
  echo fmt"  Max         : {lat_max:.3f} ms"
  echo fmt"  Écart-type  : {lat_std:.3f} ms"
  echo fmt"  P95         : {lat_p95:.3f} ms"
  echo fmt"  P99         : {lat_p99:.3f} ms"
  echo fmt"  Throughput  : {throughput:.0f} cycles/sec"
  echo fmt"  Total       : {totalElapsed:.1f} ms"
  echo ""
  echo fmt"  Métriques internes :"
  echo fmt"    stops_triggered : {h.metrics.stops_triggered}"
  echo fmt"    llm_calls       : {h.metrics.llm_calls}"
  echo fmt"    neural_calls    : {h.metrics.neural_calls}"
  echo fmt"    avg_cycle_ms    : {h.metrics.avg_cycle_time:.3f}"

when isMainModule:
  runBenchmark()
