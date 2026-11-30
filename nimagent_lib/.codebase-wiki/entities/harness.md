---
id: harness
type: entity
last_updated: "2026-05-14"
---
# harness

> **PROTOTYPE DE RECHERCHE** — Cycle cognitif M1-M7 + M16 SPA. Inspiré des modèles computationnels de la cognition (Eliasmith, Semantic Pointer Architecture). Certains modules actifs, d'autres orphelins — un nouveau modèle de machine à états est en cours de prototypage.

## Location
- `src/harness/harness_types.nim` — Types fondamentaux (V1-V5, Observation, Policy, Action)
- `src/harness/orchestrator.nim` — Cycle cognitif principal `executeCycle()`
- `src/harness/integration.nim` — Substitution des hooks `agent.hooks` par le harnais
- `src/harness/m1_router.nim` … `m9_telemetry.nim` — Modules individuels M1-M9
- `src/harness/m16_semantic_pointers.nim` — Encodage vectoriel SPA

---

## Théorie : Active Inference / Predictive Processing

Le harnais M1-M7 s'inspire de deux cadres théoriques :

1. **Active Inference** (Karl Friston) — un agent minimise la "surprise" (prédiction error) entre ses anticipations et les observations.
2. **Predictive Processing** — le cerveau est une machine de prédiction hiérarchique. Chaque niveau prédit l'entrée du niveau inférieur.

**Traduction en code** :
- `M1 Router` : pondère l'observation par la précision (V1) et l'urgence (V5)
- `M2 State` : réservoir écho 64D encode l'historique récent (intégration progressive)
- `M3 Gate` : sélection par compétition (winner-take-all, softmax, epsilon-greedy)
- `M4 Stop` : interruption prioritaire quand prédiction error > seuil
- `M5 Learning` : mise à jour TD des valeurs attendues
- `M6 Episodic` : journal des épisodes (succès/échec/violation)
- `M7 Meta` : budget effort, ratio explore/exploit

---

## Cycle M1-M7

```
o_t (Observation)
    ↓
M1 Router — admission pondérée par V1/V5
    ↓
x_t (M2 State) — réservoir écho 64D
    ↓
v_t (V*) — modulateurs V1-V5
    ↓
M3 Gate — compétition entre politiques
    ↓
a_t (Action) — sélection
    ↓
M4 Stop — interruption si menace/surprise
    ↓
M6 Episodic — journalisation
    ↓
M5 Learning — mise à jour par PE
    ↓
M7 Meta — ajustement effort/budget
```

---

## V1-V5 — Modulateurs explicites

| Variable | Nom | Rôle | Défaut | Déclencheur |
|----------|-----|------|--------|-------------|
| V1 | Precision | Confiance / incertitude | 0.5 | Erreur de calibration |
| V2 | Arousal | Éveil / vigilance | 0.3 | Urgence détectée |
| V3 | Effort | Fatigue cumulée | 0.0 | Nombre de cycles |
| V4 | Stress | Menace / régime défensif | 0.1 | Surprise + salience > 0.7 |
| V5 | Urgence | Pression temporelle | 0.0 | Événement + salience > 0.8 |

**Usage** : V1-V5 modulent tous les modules. Par exemple, une V5 élevée force M3 à privilégier les actions rapides (pas les actions exploratoires).

---

## Modules orphelins (non câblés)

| Module | Description | Statut |
|--------|-------------|--------|
| m17_world_state | World model RNN/LSTM | Orphelin |
| epistemic_policy | Politique épistémique | Orphelin |
| contradiction_detector | Détection de contradiction | Orphelin |
| uncertainty_estimator | Estimateur d'incertitude | Orphelin |
| internal_regulation | Régulation interne | Orphelin |
| learning_valuation | Évaluation valeur d'apprentissage | Orphelin |
| meta_control | Méta-contrôle (redondant inline) | Orphelin |
| cognitive_crypto | Crypto adaptative V1-V5 | Orphelin (conditionnel) |

**Pourquoi orphelins ?** Le cœur M2 (réservoir écho) est en cours de reformulation pour un nouveau modèle de machine à états. Les modules orphelins sont des prototypes avancés qui seront câblés quand le nouveau cœur sera prêt.

---

## Bugs connus (documentés, pas à corriger sans accord)
- `formatId` dans orchestrator : dead code, jamais appelé
- `agent.securityLevel = secNone` sans restauration automatique — **by design transitoire**

---

## Évolution
- 🟡 **Prototype**. Le harnais est un terrain d'expérimentation. Ne pas utiliser en production.
- 🔬 Nouveau modèle de machine à états en développement pour remplacer M2.

---
*Last updated: 2026-05-14*
