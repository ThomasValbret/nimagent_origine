---
id: swarm
type: entity
last_updated: "2026-05-13"
---
# swarm

> **Summary**: Multi-agents : bus événementiel, orchestrateur de tâches, subagents délégués, rôles spécialisés.

## Location
- `src/swarm/swarm.nim` — Façade module
- `src/swarm/bus.nim` — Bus pub/sub interne
- `src/swarm/orchestrator.nim` — Task queue, autoscaling, health monitoring
- `src/swarm/subagent.nim` — SubAgent léger avec heartbeat
- `src/swarm/rights.nim` — Profils de droits par rôle
- `src/swarm/roles/*.nim` — Prompts et droits (researcher, architect, coder, etc. — à vérifier)
- `src/swarm/swarm_tools.nim` — Outils injectés dans l'agent swarm
- `src/swarm/memory_bridge.nim` — Mémoire partagée entre agents
- `src/swarm/prompts.nim` — Templates de prompts swarm

## Responsabilités
- **Orchestrator**: file de tâches (`enqueueTask`), spawning d'agents, monitoring de santé, stratégies (round-robin, priority, load-balancing)
- **SubAgent**: agent léger avec sa propre config provider (URL, modèle, clé). Fournit `assignTask`/`executeTask`/`heartbeat`/`getOutput`
- **Bus**: événements internes (pub/sub) pour communication inter-agents
- **Swarm tools**: outils injectés (`delegate_task`, `query_agent_status`, etc.) via `enableSwarm()`
- **Memory bridge**: mémoire partagée cross-agent via graphe sémantique

## Dépendances
- `agent.nim`, `memory/basic_memory.nim`, `memory/semantic.nim`

## Dépendants
- `agent.nim` (via `enableSwarm()` qui remplace un hook)
- `cognitive/appliance.nim` (délègue aux swarm pour tâches complexes)

## Design Decisions
- Attente active dans l'orchestrateur: `sleepAsync(100)` en boucle sur le bus d'événements. Polling inefficace: devrait utiliser un `Event` async ou Future.
- `subagent.nim`: `ProviderConfig` encapsule URL/modèle/clé mais `newSubAgent` n'instancie pas toujours un vrai provider depuis cette config.
- `enableSwarm()` remplace `agent.hooks.beforeToolCall` et `onCycleEnd` similairement au harnais — risque de conflit si activé après le harnais.

## Évolution
- 🟡 Alpha. Architecture riche mais dépend du LLM pour tout (allocation de rôles, découpage de tâches).

---
*Last updated: 2026-05-13*
