# Guide du Harnais Cognitif — M1-M17

> Documentation du harnais expérimental DeepAgentNim.
> **Statut** : Prototype fonctionnel. Compile avec `-d:withHarness`.
> **Règle d'or** : Le harnais s'empile au-dessus du SDK, jamais à l'intérieur. Il ajoute des couches de sécurité, il n'en supprime aucune.

---

## 1. Taxonomie M1-M17

| Module | Rôle | Version canonique | Fichier | Maturité |
|--------|------|-------------------|---------|----------|
| M1 | Routeur de précision | **deep** : `m1_precision_router.nim` | `src/cognitive_harness/m1_precision_router.nim` | Mature |
| M2 | Réservoir d'état latent | **deep** : `m2_reservoir.nim` | `src/cognitive_harness/m2_reservoir.nim` | Mature |
| M3 | Porte de compétition politique | **deep** : `m3_policy_competition.nim` | `src/cognitive_harness/m3_policy_competition.nim` | Mature |
| M4 | Système d'arrêt d'urgence | **deep** : `m4_interrupt_system.nim` | `src/cognitive_harness/m4_interrupt_system.nim` | Mature |
| M5 | Apprentissage continu | **deep** : `m5_continuous.nim` | `src/cognitive_harness/m5_continuous.nim` | Mature |
| M6 | Mémoire épisodique prospective | **unique** : `m6_memory.nim` | `src/cognitive_harness/m6_memory.nim` | Mature |
| M7 | Méta-contrôle | **unique** : `m7_meta.nim` | `src/cognitive_harness/m7_meta.nim` | **Stub** |
| M8 | Consensus multi-agent | **unique** : `m8_consensus.nim` | `src/cognitive_harness/m8_consensus.nim` | Alpha (transport manquant) |
| M16 | Semantic Pointer Architecture | **unique** : `m16_semantic_pointers.nim` | `src/cognitive_harness/m16_semantic_pointers.nim` | Mature |
| M17 | World State Prospective | **unique** : `m17_world_state.nim` | `src/cognitive_harness/m17_world_state.nim` | Mature |

**Versions light** (`m1_router.nim`, `m2_state.nim`, `m3_gate.nim`, `m4_stop.nim`, `m5_learning.nim`) sont des simplifications utilisées par `orchestrator.nim` (ARE-Nim backend). Les versions deep sont canoniques.

---

## 2. Types fondamentaux

Définis dans `src/reflexive/harness_types.nim`.

### Variables d'état V1-V5

```nim
type StateVariables* = object
  v1_precision*: float32          # Confiance perception
  v1_uncertainty*: float32
  v1_confidence*: float32
  v2_arousal*: float32            # Niveau alerte
  v3_effort_accumulated*: float32 # Coût cumulé
  v3_fatigue_level*: float32
  v3_cost_perceived*: float32
  v4_stress_level*: float32       # Stress / menace
  v4_threat_imminent*: bool
  v5_urgency*: float32             # Urgence temporelle
  cycle_count*: int
  llm_consultation_needed*: bool
```

### Observation

```nim
type Observation* = object
  actual*: float32       # Valeur perçue
  predicted*: float32    # Valeur prédite
  salience*: float32      # Saillance (0-1)
  source*: string         # Source de l'observation
  position_x*, position_y*: float32
```

### Policy (candidat action)

```nim
type Policy* = object
  kind*: PolicyKind       # Observe, Think, Act, Retrieve, Replay, Inquire, Plan, Rest, Stop
  expected_value*: float32
  cost_estimate*: float32
  confidence*: float32
```

### Action

```nim
type Action* = object
  kind*: PolicyKind
  outcome*: ActionOutcome  # success, partial, failure, timeout
  stopped*: bool
  prediction_error*: float32
```

### Episodic Entry

```nim
type EpisodicEntry* = object
  who*: string
  what*: string
  where*: (float32, float32)
  when*: float64
  valence*: float32
  replay_count*: int
```

---

## 3. Cycle cognitif

```
Observation o_t
  → M1(Routing)     : computeRouting, shouldAdmit (seuil adaptatif T1/T2/T3)
  → M2(Reservoir)   : activate, latent state x_t
  → V1-V5 Update    : precision, fatigue, stress, urgency
  → Phase 4(Securite) : SafetyInvariant → ActionValidator → HardStop → M4(Stop)
  → M3(Selection)   : setPolicies, selectPolicy, getAction
  → M7(Meta)        : updateMetaControl, adjustSafetyInvariant
  → M5(Learning)    : updateEventDriven (TD lambda + spike-density)
  → M6(Memory)      : working.maintain, storeEpisodic (tous les 10 cycles)
```

### Phase 4 — Chaine de securite en sandwich (4 couches)

Lorsque le harnais est actif, chaque action est validee sequentiellement par :

| Couche | Module | Fonction | Comportement |
|--------|--------|----------|--------------|
| 1 | `SafetyInvariant` | `validateAction()` | Veto selon niveau (slStandard/slParanoid) + fatigue + stress |
| 2 | `ActionValidator` | `validateActionEnhanced()` | Validation contextuelle supplementaire (pattern-based) |
| 3 | `HardStop` | `checkAction()` | Liste blanche/noire de chemins systeme, outils critiques |
| 4 | `M4 Interrupt` | `checkStop()` | Detection surprise, fatigue, stress, duree cycle |

Si une couche bloque, l'action est marquee `aoAborted` et le cycle s'arrete (soft stop pour couches 1-3, hard stop pour M4 critical).

### Mode de fonctionnement

| Mode | Description |
|------|-------------|
| `hmMixed` | Mixte : LLM + neural |
| `hmAutonomous` | Autonome : outils sans LLM (threshold 10 succès) |
| `hmObserveOnly` | Observation seule |
| `hmLLMOnly` | LLM seul (désactive le cycle neural) |

---

## 4. Intégration avec agent.nim

### Activation

```nim
import nimagent
when defined(withHarness):
  import nimagent/harness/integration

let agent = newAgent("Deep", provider)
when defined(withHarness):
  enableHarness(agent)
```

### Architecture en sandwich (du bas vers le haut)

1. **LLM Provider** — OpenAI, Ollama, etc.
2. **SDK Security** (`core/security.nim`) — Validation technique (chemins, commandes, XSS) — **toujours actif**
3. **Harnais M1-M7 + V1-V5** — Cycle cognitif — **conditionnel** (`-d:withHarness`)
4. **Safety Invariants** (`harness/safety_invariants.nim`) — Veto fatigue/stress/niveau de securite
5. **Action Validator** (`harness/action_validator.nim`) — Validation contextuelle supplementaire
6. **Hard Stop** (`harness/hard_stop.nim`) — Chemins systeme, outils critiques
7. **M4 Interrupt** (`harness/m4_interrupt_system.nim`) — Detection surprise, fatigue, stress
8. **Superviseur cognitif** (`cognitive/security_check.nim`) — Reflexion LLM
9. **HITL** (`swarm/human_in_the_loop.nim`) — Confirmation explicite

> **Important** : Les couches 3-7 ne sont actives que si `-d:withHarness` est passe a la compilation. Sans ce flag, l'agent fonctionne normalement avec la securite SDK (couche 2) + hooks standards. Le harnais ajoute des garde-fous, il n'en supprime aucun.

### Hooks installés par enableHarness

| Hook | Rôle |
|------|------|
| `beforeInferenceEnriched` | Exécute cycle M1-M4 + spreading activation sémantique + mode switching |
| `beforeToolCall` | Validation SDK → Safety Invariants → Action Validator → Hard Stop → M4 Interrupt → Cognitive → HITL |
| `onInferenceBypass` | Autonome : appels outils sans LLM en mode hmAutonomous |
| `onCycleEnd` | M5 save + M6 episodic log + M16 encoding + disk persistence |

---

## 5. M16 — Semantic Pointer Architecture

Fichier : `src/cognitive_harness/m16_semantic_pointers.nim` (~478 lignes)

### Opérations HRR (Holographic Reduced Representations)

| Opération | Description |
|-----------|-------------|
| `circularConvolve` | Binding de vecteurs (multiplication élément-wise fréquentielle) |
| `involution` | Inversion approximative pour unbinding |
| `unbind` | Décodage par involution + convolution |
| `superpose` | Superposition vectorielle (addition normalisée) |
| `dot` | Similarité cosinus |
| `cleanup` | Factorization par recherche exhaustive dans le dictionnaire |

### Encodeurs

| Encodeur | Fonction |
|----------|----------|
| `encodeConcept` | Concept atomique |
| `encodeRoleFiller` | Role-filler binding |
| `encodeEpisode` | Épisode (who/what/where/valence) |
| `encodeRule` | Règle if-then |
| `encodeSequence` | Séquence avec marqueurs positionnels |
| `encodeHierarchy` | Hiérarchie nested |
| `encodeStateVariables` | Bind V1-V5 en un vecteur sémantique |

### Persistence

```nim
saveSymbols(path)   # Sauvegarde le dictionnaire de vecteurs
loadSymbols(path)   # Recharge (critique pour éviter la dérive)
```

---

## 6. M17 — World State Prospective

Fichier : `src/cognitive_harness/m17_world_state.nim` (~581 lignes)

### Composants

| Composant | Description |
|-----------|-------------|
| `WorldGraph` | Graphe explicite (entités + relations + indices) |
| `RNN Elman` | Cellule récurrente simple |
| `LSTM` | Cellule LSTM avec Xavier init |

### Fonctions clés

| Fonction | Description |
|----------|-------------|
| `stepRNN` | Avance RNN d'un pas |
| `stepLSTM` | Avance LSTM d'un pas |
| `encodeObservationToWorld` | Intègre observation dans WorldGraph |
| `updateHybrid` | Fusion graphe explicite + RNN |
| `predictFuture` | Simulation forward avec decaying confidence |
| `getWorldContextForLLM` | Résumé textuel pour injection dans context LLM |

---

## 7. Compilation et activation

### Flags

| Flag | Commande | Modules activés |
|------|----------|-----------------|
| `withHarness` | `nim c -d:release -d:withHarness agent.nim` | Integration + Orchestrator (light) ou CognitiveCycle (deep) |
| `withTelemetry` | `nim c -d:release -d:withHarness -d:withTelemetry agent.nim` | + Télémétrie chiffrée AES-256-GCM |

### Light vs Deep

Le harnais compile en deux modes :
- **Light** (`orchestrator.nim`) : M1-M7 simplifiés, ARE-Nim backend, plus rapide, moins de mémoire.
- **Deep** (`cognitive_cycle.nim`) : M1-M7 complets, ESN 64D, TD lambda, Semantic Pointers, World State.

Le choix est déterminé par les imports internes. `integration.nim` sélectionne automatiquement.

---

## 8. Maturité par module

| Module | Maturité | Risque |
|--------|----------|--------|
| M1 deep | Mature | Seuil adaptatif OK |
| M2 deep | Mature | ESN stable |
| M3 deep | Mature | Security context OK |
| M4 deep | Mature | Callbacks OK |
| M5 continuous | Mature | TD lambda OK |
| M6 | Mature | Working + episodic OK |
| M7 | **Alpha** | Meta-controle heuristique fonctionnel. Ajuste dynamiquement M3 (explore/exploit), M4 (stop threshold), M5 (learning rate), V3 (effort budget) selon V1-V5 + variance recompense. Modulation des seuils SafetyInvariant (Option B). |
| M8 | Alpha | Transport manquant |
| M16 | Mature | Mathématiques HRR correctes |
| M17 | Mature | Hybrid OK |
| Integration | Alpha | Hook chaining complexe |
| Orchestrator | Alpha | Heuristique, pas de tests automatisés |
| CognitiveCycle | Alpha | MetaM7 inline |

---

## 9. Lab EXP-001 à EXP-008

| Exp | Module | Statut |
|-----|--------|--------|
| EXP-002 | M6 Prospective | Terminée |
| EXP-003 | Appliance Credit | Terminée |
| EXP-004 | M17 Prospective | Terminée |
| EXP-005 | M1 Adaptive | Terminée |
| EXP-006 | M3 Contextualized | Terminée |
| EXP-007 | Security Layers | Terminée |
| EXP-008 | Fédération | **En cours** |

---

## 10. Tests du harnais

Actuellement : `tests/test_cognitive.nim` couvre templates + appliance.

Besoin : `tests/test_harness.nim` validant le cycle M1-M7 avec observations simulées.

---

*Dernière mise à jour : 2026-05-19*
