---
id: showcase_v0_1_1
type: decision
last_updated: "2026-05-14"
---
# ADR-003: Github Showcase v0.1.1 — Exclusion sélective des protoypes

## Contexte
Le SDK nimagent contient un dépôt dev (`nimagent_lib`) avec 142 fichiers source comprenant :
- Un **noyau stable** (ReAct, providers, tools, mémoire basique, runtime, utils)
- Des **prototypes expérimentaux** (harnais M1-M7, swarm, cognitive appliance, mémoire avancée M6)
- Un **stub crypto** (quantum_crypto.nim — PRNG non sécurisé)

L'objectif était de créer un dépôt public (`nimagent`) montrant une image de marque sérieuse sous licence Apache 2.0, sans distribuer les modules non matures.

## Décision
1. **Exclusion par défaut** : ne pas transférer harness/, swarm/, cognitive/, network/, ui/, security/quantum_crypto.nim, memory avancée (vector, episodic, semantic, working, procedural, prospective, letta, m6).
2. **Inclusion des modules critiques** : core/security.nim (sécurité), skills/skill_manager.nim (extensibilité), validation/json_schema.nim (validation), tools/builtin/computer_control.nim (démonstration fonctionnelle).
3. **Traduction EN obligatoire** : toutes les docstrings françaises des modules transférés doivent être passées en anglais.
4. **Valeurs en dur conservées dans work** : le dépôt showcase ne contient aucune valeur utilisateur (chemins perso, modèles spécifiques). Ces valeurs restent dans le dépôt dev.

## Conséquences
- Le github montre 30 modules source — un sous-ensemble cohérent et compilable
- Les tests (15 suites) passent tous
- Aucune mention de modules exclus dans src/, tests/, docs/, nimble
- `README.md` reflète exactement le périmètre du dépôt

## Modules présents vs absents
| Présent | Absent |
|---------|--------|
| agent, messages, config, core/security | harness M1-M16 |
| providers (7), runtime (3), utils (3) | swarm, cognitive, network, ui |
| tools (registry, permissions, calculator, time, workspace, computer_control) | letta, M6, quantum_crypto |
| skills, validation | agent_profiles, Eve.nim |
| memory/basic_memory | memory avancée (vector, episodic...) |

---
*Last updated: 2026-05-14*
