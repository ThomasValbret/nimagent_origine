# Index des Expériences — nimagent_lab

## Format
Chaque entrée suit le template `TEMPLATE.md`. Les sections vides sont remplies au fur et à mesure de l'avancement.

---

## Tableau récapitulatif

| ID | Date | Titre | Statut | Module concerné | Théories testées |
|----|------|-------|--------|-----------------|-----------------|
| EXP-001 | 2026-05-16 | M5 : Du tabulaire au continu | **Terminée** | M5 (Learning) | T1 (Confirmée), T2 (Rejetée), T3 (Confirmée), T4 (Non testée) |
| EXP-002 | 2026-05-16 | M6 : Prospective statique → active | **Terminée** | M6 (Memory) | T1 (Deadline pressure), T2 (Trigger precondition), T3 (Effort budget allocation) |
| EXP-003 | 2026-05-16 | Appliance : Décomposition heuristique → apprentissage | **Terminée** | Appliance (Planification) | T1 (Bandit contextuel), T2 (Template scoring), T3 (Hierarchical RL) |
| EXP-004 | 2026-05-16 | M17 : World model rétrospectif → prospectif | **Terminée** | M17 (World State) | T1 (RNN forward), T2 (Rule-based projection), T3 (Diffusion symbolique) |
| EXP-005 | 2026-05-16 | M1 : Router statique → adaptatif | **Terminée** | M1 (Routing) | T1 (Allostatic calibration), T2 (Surprise gating), T3 (Habituation) |
| EXP-006 | 2026-05-16 | M3 : Sélection compétitive → contextualisée | **Terminée** | M3 (Gate) | T1 (Mode-gated selection), T2 (Security veto pre-filter), T3 (Confidence threshold) |
| EXP-007 | 2026-05-16 | Sécurité : Interception ponctuelle → couches | **Terminée** | Security (Global) | T1 (Cascade indépendante), T2 (Consensus M1-M7), T3 (Escalation temporisée) |
| EXP-008 | 2026-05-16 | Architecture : Monolithique → fédération | En cours | Architecture (Global) | T1 (Microservice SSM), T2 (Neuro-symbolique intégrée), T3 (World model externalisé) |

---

## Dépendances entre expériences

```
EXP-001 (M5 continu)
  └─> EXP-002 (M6 prospective active) — M6 injecte des pseudo-récompenses dans M5
  └─> EXP-004 (M17 prospectif) — M17 simule, M5 évalue la valeur des trajectoires

EXP-003 (Appliance credit assignment)
  └─> EXP-002 (M6 prospective) — Appliance utilise M6 pour backward chaining
  └─> EXP-007 (Sécurité couches) — Appliance évalue la qualité des plans post-sécurité

EXP-005 (M1 adaptatif)
  └─> EXP-001 (M5 continu) — M1 route vers M2 dont M5 apprend la valeur

EXP-006 (M3 contextualisée)
  └─> EXP-007 (Sécurité couches) — M3 pré-filtre par les couches de sécurité

EXP-008 (Fédération)
  └─> Tous — Architecture cible qui intègre les résultats des EXP 1-7
```

---

## Compétences acquises (skills potentiels)

*(À remplir après chaque expérience terminée)*

| Skill | Expérience source | Description |
|-------|-----------------|-------------|
| `nimagent-harness-rl-reservoir` | EXP-001 | Apprentissage RL linéaire sur réservoir neuronal (ESN) en Nim pur : TD(λ), alpha adaptatif à la surprise, généralisation zero-shot par similarité latente. |

---

## Règles du lab

1. **Pas d'implémentation sans carnet** : Aucun code ne modifie le harnais sans une entrée EXP correspondante.
2. **Falsification obligatoire** : Chaque EXP doit définir un test qui, s'il échoue, invalide la théorie.
3. **Mesure avant interprétation** : La section « Ce qu'on observe » est remplie avant « Comment on l'explique ».
4. **Compétence extraite** : À la fin de chaque EXP, une compétence généralisable est identifiée pour devenir un skill.
