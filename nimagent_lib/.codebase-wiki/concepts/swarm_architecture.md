---
id: swarm_architecture
type: concept
last_updated: "2026-05-13"
---
# Architecture Swarm

> Multi-agents décentralisés. Décomposition de tâche, délégation, bus événementiel, autoscaling.

## Flux
```
Agent Principal (SwarmLead)
  → décompose tâche (cognitive appliance ou heuristique)
  → ajoute à TaskQueue (prio + stratégie)
  → SwarmOrchestrator
       ├── spawnAgentForTask(task, role)
       │       → SubAgent (provider + config indépendante)
       │       → heartbeat monitoring
       ├── publish sur Bus (progress, résultat, erreur)
       └── processQueue (sleepAsync(100) polling)
  → merge résultats (memory_bridge + semantic graph)
```

## Composants
| Composant | Rôle | Étendue |
|-----------|------|---------|
| Orchestrator | File de tâches, autoscaling, stratégie | Global |
| SubAgent | Exécutant léger avec heartbeat | Par tâche |
| Bus | Pub/sub interne | Global |
| Memory Bridge | Mémoire partagée via graphe sémantique | Global |
| Rights | ACL par rôle (researcher, architect, coder…) | Par agent |
| Roles | Prompts et capacités spécialisées | Statique |

## Activation
`enableSwarm()` remplace deux hooks de l'agent:
- `onCycleEnd` → publie le résultat sur le bus, met à jour l'orchestrateur
- `beforeToolCall` → si `delegate_task` est appelé, redirige vers l'orchestrateur

## Problèmes connus
- **Polling**: `processQueue` fait `sleepAsync(100)` en boucle. C'est un anti-pattern async. Devrait utiliser un `Event` ou une Future complétée par le bus.
- **Dépendance LLM**: le rôle swarm est deviné par sous-chaîne (`research`, `design`, `implement`), pas par classification LLM.
- **Conflits de hooks**: `enableSwarm` et `enableHarness` se remplacent mutuellement si l'ordre d'activation est mauvais.

## Théorie
L'approche swarm dans nimagent est un mélange de:
- **BOIDS**: agents autonomes avec règles locales
- **Global Workspace Theory**: bus central de diffusion
- **Multi-Agent Reinforcement Learning**: pas de coordination centralisée forte

*Concept page enrichie.*
