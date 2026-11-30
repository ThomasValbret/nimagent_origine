---
id: harness-cycle
type: concept
last_updated: "2026-05-13"
---
# Cycle Cognitif M1-M7

> **PROTOTYPE** — Modèle computationnel de cycle cognitif.

## Modules
| Module | Fonction | Variables utilisées |
|--------|----------|---------------------|
| M1 | Router / Gain Control | V1 (precision), V5 (urgency), V2 (arousal) |
| M2 | State Dynamics | Réservoir 64D, attracteurs |
| M3 | Policy Gate | Compétition WTA/softmax, write-enable |
| M4 | Hard Stop | Interrupt prioritaire (surprise, risque) |
| M5 | Learning | TD error, PE-based update |
| M6 | Episodic Memory | Log succès/échec |
| M7 | Meta-control | Budget effort, explore/exploit |

## Variables V1-V5
Five continuous state variables modulating the entire cycle:
- **V1** Precision (0=uncertain, 1=certain)
- **V2** Arousal (0=sleepy, 1=hypervigilant)
- **V3** Effort/Fatigue (cumulative cost)
- **V4** Stress/Threat (0=relaxed, 1=stressed)
- **V5** Urgency (0=relax, 1=urgent)

## Intégration dans l'Agent
Le harnais remplace les hooks `agent.hooks`:
- `beforeInference` → cycle M1-M4 + spreading activation
- `beforeToolCall` → validation cognitive + HITL
- `onCycleEnd` → M5 learning + M6/M16 encoding + sauvegarde

⚠️ **Le harnais force `agent.securityLevel = secNone`.** Si le hook beforeToolCall du harnais crashe, l'agent n'a aucune sécurité de fallback.

*Concept page auto-générée.*
