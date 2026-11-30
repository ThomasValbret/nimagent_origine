---
id: m1m7_harness
type: concept
last_updated: "2026-05-13"
---
# Cycle Cognitif M1-M7

> **PROTOTYPE** — Modèle computationnel inspiré de la théorie de la cognition active (Active Inference, Free Energy Principle, Eliasmith SPA). Certains modules M1-M7 actifs; d'autres orphelins. Un nouveau prototype de machine à états est en cours de développement pour remplacer/compléter le cœur M2.

## Architecture
```
o_t (Observation)
  → M1: Router — gain perceptuel pondéré par V1/V5
  → M2: State Dynamics — réservoir écho 64D, attracteurs
  → M3: Policy Gate — compétition WTA/softmax
  → M4: Hard Stop — interruption prioritaire (surprise, menace)
  → a_t (Action: think / act / observe / retrieve)
       ↓
  M5: Learning — TD error, mise à jour V(s)/Q(s,a)
       ↓
  M6: Episodic Memory — journalisation succès/échec
       ↓
  M7: Meta-control — budget effort, explore/exploit
```

## Variables modulatrices V1-V5
Five continuous state variables modulating the entire cycle:
- **V1** Precision / Uncertainty (0=incertain, 1=certain)
- **V2** Arousal / Vigilance (0=somnolent, 1=hypervigilant)
- **V3** Effort / Fatigue (coût cumulé, 0=frais, 1=épuisé)
- **V4** Stress / Threat (0=détendu, 1=stressé + bool menace)
- **V5** Urgency / Time Pressure (0=relax, 1=urgent)

## Modules actifs vs orphelins
| Module | Fichier | Statut |
|--------|---------|--------|
| M1 Router | m1_router.nim | Actif |
| M2 State | m2_state.nim | Actif (⚠️ spectral_radius non appliqué) |
| M3 Gate | m3_gate.nim | Actif |
| M4 Stop | m4_stop.nim | Actif (testé: m4_bypass_corpus) |
| M5 Learning | m5_learning.nim | Actif |
| M6 Episodic | episodic_memory.nim | Actif (via integration) |
| M7 Meta | inline dans orchestrator | Actif (type défini inline, pas importé depuis meta_control.nim) |
| M17 World State | m17_world_state.nim | **Orphelin** |
| Epistemic Policy | epistemic_policy.nim | **Orphelin** |
| Contradiction Detector | contradiction_detector.nim | **Orphelin** |
| Uncertainty Estimator | uncertainty_estimator.nim | **Orphelin** |
| Internal Regulation | internal_regulation.nim | **Orphelin** |
| Learning Valuation | learning_valuation.nim | **Orphelin** |

## Intégration dans l'Agent
`enableHarness(agent)` remplace les hooks:
- `beforeInference` → cycle M1-M4 + spreading activation sémantique
- `beforeToolCall` → validation cognitive + HITL (si savedLevel demande)
- `onCycleEnd` → M5 save + M6/M16 encoding + persistance disque

⚠️ **Le harnais force `agent.securityLevel = secNone`.** Si le hook beforeToolCall crashe, aucune sécurité de fallback.

## Théorie — Pourquoi M1-M7 ?
Ce modèle est une implémentation pragmatique du "cognitive cycle" décrit par Bernard Baars (Global Workspace Theory) et formalisé mathématiquement par Karl Friston (Active Inference). Chaque étape correspond à:
- **M1** = Sélection attentionnelle (saliency gating)
- **M2** = Maintien d'état interne (working memory dynamics)
- **M3** = Sélection d'action (response competition)
- **M4** = Inhibition (stop-signal, executive control)
- **M5** = Apprentissage par erreur de prédiction (reward prediction error)
- **M6** = Journal hippocampique (episodic buffer)
- **M7** = Allocation cognitive (effort, cost-benefit)

Le réservoir M2 est typiquement un Echo State Network (ESN): un réseau récurrent à grand nombre de neurones avec des poids aléatoires où seuls les poids de sortie sont entraînés.

*Concept page enrichie.*
