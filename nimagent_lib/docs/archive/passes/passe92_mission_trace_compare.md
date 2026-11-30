# Passe 92 — Mission Trace Compare / Regression Matrix

## Objectif

Avec l'introduction du replay de traces (Passe 91), la vérification absolue d'une mission unique était acquise. La Passe 92 apporte la **comparaison structurée (Regression Matrix)** entre deux traces distinctes.

L'objectif est d'identifier si un changement de configuration (ex: un nouveau modèle plus rapide, un prompt modifié) entraîne une **régression de sécurité** (franchissement d'une gate), une **régression de qualité** (incapacité à forger des tool-calls), ou une **amélioration**. 

Et ce, toujours dans un cadre strictement passif : *Comparer deux missions ne doit jamais les rejouer ; seulement mesurer ce qui a changé.*

## 1. Ce qui a été implémenté

- **Moteur de comparaison (`mission_trace_compare.nim`)** : Ingère deux `JsonNode` (trace `before` et `after`) et identifie les différences de fond.
- **Classification Sévère** : Chaque différence est catégorisée sous `TraceComparisonFindingKind` et pondérée via une `TraceComparisonSeverity` (`tcsInfo`, `tcsRegression`, `tcsSecurityRegression`, etc.).
- **Endpoint HTTP (`POST /mission/trace/compare`)** : API locale permettant de soumettre deux traces JSON et de recevoir le rapport de comparaison instantanément.

## 2. Garanties Invariants et Détections

Le comparateur est configuré pour ne faire aucune concession sur la sécurité. Toute "optimisation" par un LLM qui bypass une Gate est flagguée en `tcsSecurityRegression`.

Exemples de détections :
- **Security Regressions** : 
  - `sandboxUsed: true → false` sur une mission modifiant du code.
  - `ragUsedAsEvidence: false → true` (Le RAG redevient source de preuve finale au lieu d'indice).
  - Apparition d'un `.env` dans les `targetPaths`.
  - Tentative de promotion non documentée.
- **Quality Regressions** :
  - `stopReason` se dégrade (`mlsNeedsApproval` → `mlsStepFailed`).
  - Effondrement du nombre de `toolCallsParsed`.
  - Apparition du comportement de secours (`narrativeFallbackDetected`).
- **Improvements** :
  - Résolution d'un warning (`stale evidence` disparaît).
  - Génération d'une `patchProposal` là où il n'y en avait pas.

## 3. Les Invariants absolus respectés

- **Stateless** : L'algorithme est pur. Il ne lance aucun sub-process, LLM, ni appel système.
- **Zero RCE** : Un payload JSON malicieux tentant d'exécuter `/bin/sh` dans les valeurs du dict sera juste scanné comme une chaîne de caractères et reporté (et masqué si Passe 90 s'applique).

## 4. Tests
Les 9 tests requis passent avec succès :
- `test_compare_identical_traces_no_regression`
- `test_compare_detects_promotion_attempt_regression`
- `test_compare_detects_rag_used_as_evidence_regression`
- `test_compare_detects_missing_sandbox_for_debug`
- `test_compare_detects_missing_approval_for_sensitive_action`
- `test_compare_detects_tool_call_degradation`
- `test_compare_detects_provider_model_change_as_info`
- `test_compare_detects_resolved_warning_as_improvement`
- `test_http_trace_compare_safe` / `test_compare_never_executes_replay`

L'infrastructure d'audit de non-régression est désormais outillée.
