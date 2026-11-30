## benchmark_harness_overhead.nim
## ================================
## Mesure le surcoût de performance du harnais cognitif M1-M7
## par rapport à une boucle nue sans traitement cognitif.
##
## Usage : nim c -r tests/benchmark/benchmark_harness_overhead.nim
##
## Métriques :
##   - Temps boucle nue (baseline)
##   - Temps avec orchestrateur M1-M7 complet
##   - Delta absolu (ms)
##   - Delta relatif (%)

import std/[times, math, strformat, json]
import "../../src/cognitive_harness/orchestrator"
import "../../src/reflexive/harness_types"

const
  WARMUP   = 50
  BENCH_N  = 200
  DIM      = 64

proc mockObs(i: int): Observation =
  result = initObservation(otPerceptual, "bench_overhead", %*{"i": i})
  result.salience   = 0.5
  result.actual     = float32(i mod 10) / 10.0
  result.predicted  = result.actual
  result.position_x = 0.0
  result.position_y = 0.0

# ─── Baseline : boucle nue sans traitement cognitif ───

proc runBaseline(): float64 =
  ## Simule uniquement la création d'une observation et un no-op
  var acc = 0.0
  for i in 0..<WARMUP:
    let obs = mockObs(i)
    acc += obs.salience
  let t0 = epochTime()
  for i in 0..<BENCH_N:
    let obs = mockObs(i)
    acc += obs.salience   # no-op cognitif
  let elapsed = (epochTime() - t0) * 1000.0
  if acc > 1e10: echo "."  # évite dead-code elimination
  result = elapsed / BENCH_N.float64

# ─── Benchmark complet M1-M7 ───

proc runHarness(): float64 =
  var h = newHarnessOrchestrator("bench-overhead", state_dim = DIM)
  for i in 0..<WARMUP:
    discard h.executeCycle(mockObs(i))
  let t0 = epochTime()
  for i in 0..<BENCH_N:
    discard h.executeCycle(mockObs(i))
  let elapsed = (epochTime() - t0) * 1000.0
  result = elapsed / BENCH_N.float64

proc runBenchmark() =
  echo "=== Benchmark : Surcoût du Harnais Cognitif M1-M7 ==="
  echo fmt"  N mesures : {BENCH_N} par phase"
  echo ""

  echo "  Phase 1 : Baseline (boucle nue)"
  let baseline = runBaseline()
  echo fmt"    Latence moyenne : {baseline:.4f} ms/cycle"

  echo "  Phase 2 : Harnais M1-M7 complet"
  let harness = runHarness()
  echo fmt"    Latence moyenne : {harness:.4f} ms/cycle"

  let delta_abs = harness - baseline
  let delta_pct = if baseline > 0.0: (delta_abs / baseline) * 100.0 else: 0.0

  echo ""
  echo "=== Résultats ==="
  echo fmt"  Baseline          : {baseline:.4f} ms"
  echo fmt"  Harnais M1-M7     : {harness:.4f} ms"
  echo fmt"  Surcoût absolu    : +{delta_abs:.4f} ms"
  echo fmt"  Surcoût relatif   : +{delta_pct:.1f}%"
  echo ""
  if delta_pct < 50.0:
    echo "  ✓ Surcoût < 50% — harnais performant"
  elif delta_pct < 200.0:
    echo "  ⚠ Surcoût modéré (50-200%) — acceptable pour tâches non temps-réel"
  else:
    echo "  ✗ Surcoût élevé (> 200%) — optimisation recommandée"

when isMainModule:
  runBenchmark()
