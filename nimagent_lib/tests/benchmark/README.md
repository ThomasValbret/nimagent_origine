# Benchmarks — nimagent_lib

Outils de mesure de performance pour le SDK nimagent. Ces benchmarks ne font pas partie de la suite de tests CI/CD (`nimble test`), mais permettent de mesurer objectivement les caractéristiques de performance de l'architecture.

## Fichiers

| Fichier | Description | Durée estimée |
|---------|-------------|---------------|
| `benchmark_react_cycle.nim` | Latence complète d'un cycle M1-M7 (médiane, P95, P99, throughput) | ~5s |
| `benchmark_harness_overhead.nim` | Surcoût relatif du harnais cognitif vs boucle nue | ~3s |

## Usage

```bash
# Benchmark cycle ReAct complet
nim c -r tests/benchmark/benchmark_react_cycle.nim

# Benchmark surcoût du harnais
nim c -r tests/benchmark/benchmark_harness_overhead.nim
```

En mode release (5-10x plus rapide) :
```bash
nim c -d:release -r tests/benchmark/benchmark_react_cycle.nim
```

## Métriques produites

### benchmark_react_cycle
- **Min / Médiane / Max** : distribution des latences par cycle (ms)
- **P95 / P99** : percentiles de latence (garanties de performance)
- **Écart-type** : stabilité du timing
- **Throughput** : cycles traités par seconde
- **Compteurs internes** : stops_triggered, llm_calls, neural_calls

### benchmark_harness_overhead
- **Baseline** : latence d'une boucle nue sans traitement cognitif
- **Harnais M1-M7** : latence avec le pipeline cognitif complet
- **Surcoût absolu** : delta en millisecondes
- **Surcoût relatif** : pourcentage d'overhead

## Résultats de référence (Debug build, Nim 2.2.10, Linux x86-64)

> Mesurés le 2026-06-14. CPU : AMD/Intel 64-bit, build debug (`-d:debug`).

| Benchmark | Médiane | P95 | P99 | Throughput |
|-----------|---------|-----|-----|------------|
| ReAct cycle (debug) | 0.224 ms | 0.282 ms | 0.318 ms | ~4 272 cycles/s |
| ReAct cycle (release) | ~X ms | — | — | à mesurer |
| Harness overhead (debug) | +0.223 ms vs baseline | — | — | baseline: ~0.001 ms |

> **Note** : Le surcoût relatif en debug build est élevé (>200%) car la baseline nue est quasi instantanée (~1 µs). En release, les deux sont optimisés et le ratio converge. Le chiffre absolu (+0.22 ms/cycle) reste l'indicateur le plus pertinent.


## Interprétation du surcoût

| Seuil | Évaluation |
|-------|------------|
| < 50% | ✓ Harnais performant |
| 50–200% | ⚠ Acceptable pour tâches non temps-réel |
| > 200% | ✗ Optimisation recommandée |
