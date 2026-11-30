# Roadmap — nimagent_lib

> Propositions d'amélioration et de suite à donner au projet.
> Rédigé suite à l'audit global du 2026-05-18.

---

## 1. Améliorations du harnais

### M7 Meta-Control (P0)
M7 (`m7_meta.nim`) est actuellement un stub (rolling average + random explore). Il doit devenir un vrai métacontrôleur qui ajuste dynamiquement :
- **Learning rate M5** selon la variance de la récompense
- **Threshold M4** selon le taux de faux positifs
- **Explore/exploit M3** selon la saturation des policies
- **Effort budget** selon les métriques de cycle

**Implémentation** : ~200 lignes, pas de nouvelle dépendance.

### M8 Transport réel (P1)
M8 (`m8_consensus.nim`) a la logique consensus/vote mais `sendMessage` est un echo. Implémenter :
- Transport WebSocket via `std/asyncnet`
- Découverte d'agents via multicast UDP local
- Heartbeat et détection de panne

**Implémentation** : nouveau module `swarm/transport_websocket.nim`, ~300 lignes.

### Unification M1-M5 (P2)
Les versions light (`m1_router.nim`, `m2_state.nim`, `m3_gate.nim`, `m4_stop.nim`, `m5_learning.nim`) et deep (`m1_precision_router.nim`, `m2_reservoir.nim`, etc.) coexistent. La duplication complique la maintenance.

**Stratégie** : refactoriser `orchestrator.nim` pour utiliser les deep modules. Si la latence devient un problème, profiler et optimiser les deep modules (le code ESN de M2 est déjà optimisé avec unrolling x4).

**Risque** : casser le backend ARE-Nim. **Mitigation** : tests de régression avec observations simulées.

### Tests du harnais (P1)
Créer `tests/test_harness.nim` validant :
- Cycle M1-M7 complet avec observation simulée
- Transition de modes (hmMixed → hmAutonomous)
- Arrêt M4 sur stress/fatigue simulés
- Persistance M5/M6/M16 roundtrip

---

## 2. Améliorations des modules tiers

### Tests (P0)
Couverture actuelle : 7 tests (agent, tools, memory, providers, token counter, cognitive).

Besoins :
- `tests/test_companion.nim` — communication_analyzer, neuroa, skill_parser
- `tests/test_swarm.nim` — bus, orchestrator, subagent, memory_bridge
- `tests/test_crypto.nim` — crypto_module (AES-256-GCM roundtrip)
- `tests/test_autonomy.nim` — mission_manager, autonomy_engine, long_term_task
- `tests/test_harness.nim` — cycle M1-M7 (voir ci-dessus)
- `tests/test_security.nim` — fuzzing path traversal et command injection

### CI/CD (P1)
Script GitHub Actions ou GitLab CI :
```yaml
- nim check src/nimagent.nim
- nim check -d:withHarness src/nimagent.nim
- nim check -d:withHarness -d:withTelemetry src/nimagent.nim
- nim c -r tests/test_tools.nim
- nim c -r tests/test_memory.nim
- nim c -r tests/test_react.nim
- nim c -r tests/test_providers.nim
```

### Package Nimble (P1)
Publier sur Nimble packages pour `nimble install nimagent`.
Mettre à jour `nimagent.nimble` avec toutes les dépendances.

### Semantic Pointer Web (P2)
`web/site/semantic-pointer/` est une application complète mais monolithique.
Décider :
- **Option A** : Garder dans le monorepo (plus simple pour les releases synchronisées)
- **Option B** : Extraire en `nimagent-web` (plus clair pour les contributeurs)

Recommandation : Option A pour l'instant, extraire quand l'API web sera stabilisée.

---

## 3. Vision large

### LangGraph-style Editor (P2)
Intégrer un éditeur visuel de graphes d'agents (type GraphWright) connecté au swarm/orchestrator.
- Graphe drag-and-drop dans le navigateur
- Export JSON → import par `swarm/modes.nim` (runChain, runParallel, runMapReduce)
- Visualisation en temps réel des états des nœuds

### Fédération — EXP-008 (P1)
Architecture fédérée où les agents communiquent via un protocole standard.
- Protocole : M8 consensus + transport WebSocket/TCP
- Registry : annuaire d'agents par capability
- Routing : intelligent basé sur latence/reliability
- Sécurité : échange de clés Kyber + signatures

### Fine-tuning local (P2)
Intégration d'un module de fine-tuning LoRA/QLoRA pour adapter des modèles locaux (Ollama/LM Studio).
- Chargement de datasets JSONL
- Entraînement via `torch` ou `transformers` (Python bridge)
- Déploiement du modèle fine-tuné dans le provider local

### Benchmark standardisé (P1)
Créer `tests/benchmark/` mesurant :
- **Latence** : temps moyen par cycle ReAct (ms)
- **Coût token** : tokens input/output par tâche
- **Taux de réussite** : % de tâches complétées correctement
- **Surcharge harnais** : delta de latence avec/without `-d:withHarness`

Jeux de tests : HumanEval (coding), GSM8K (math), SWE-bench Lite (software engineering).

---

## 4. Priorisation

| Priorité | Projet | Effort | Impact |
|----------|--------|--------|--------|
| P0 | Tests manquants (companion, swarm, crypto, autonomy, security) | 2-3 jours | Très haut |
| P0 | M7 Meta-Control | 1 jour | Haut |
| P1 | CI/CD | 0.5 jour | Haut |
| P1 | M8 Transport réel | 2-3 jours | Moyen |
| P1 | Benchmark standardisé | 2 jours | Moyen |
| P1 | Package Nimble | 0.5 jour | Haut |
| P2 | Unification M1-M5 | 3-5 jours | Moyen |
| P2 | Fédération EXP-008 | 1-2 semaines | Très haut (stratégique) |
| P2 | LangGraph Editor | 1-2 semaines | Moyen |
| P2 | Fine-tuning local | 1 semaine | Moyen |

---

## 5. Risques et dépendances

- **M7 Meta-Control** : risque de sur-apprentissage si les paramètres ajustés sont trop sensibles. Commencer avec des règles heuristiques simples, pas de RL complexe.
- **Fédération** : nécessite une spec de protocole. Proposer un draft dans `docs/specs/protocol_federation.md` avant implémentation.
- **Unification M1-M5** : risque de casser ARE-Nim. Exiger des tests de régression avant merge.
- **LangGraph Editor** : dépend de la stabilité de l'API swarm. Attendre que `swarm/orchestrator.nim` soit testé.

---

*Roadmap rédigée le 2026-05-18 — à réviser après chaque itération.*
