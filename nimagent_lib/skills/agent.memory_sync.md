# agent.memory_sync

## Quand utiliser

Quand l'utilisateur demande de :
- synchroniser la mémoire avec le hub
- flusher les actions vers le serveur mémoire
- récupérer le contexte d'une mission depuis le hub
- vérifier si une action a déjà été faite (idempotence)
- consigner une décision de design avec justification

## Principe

L'agent peut être configuré avec un **backend mémoire** (`MemoryBackend`) qui enregistre automatiquement chaque appel d'outil. Deux implémentations existent :
- `LocalMemoryBackend` : fichiers JSON/JSONL locaux (fonctionne sans serveur)
- `HubMemoryBackend` : client HTTP vers un hub Synaptex-DeepHub (port 17471)

## Actions disponibles

### Via le backend attaché à l'agent

- `agent.memory.backend.logAction(rec)` : enregistre une action manuellement
- `agent.memory.backend.hasBeenDone(tool, target, args)` : vérifie si une action identique a déjà réussi
- `agent.memory.backend.recallContext(objective, limit)` : recherche textuelle dans l'historique d'actions
- `agent.memory.backend.sync()` : flushe les buffers vers le stockage persistant
- `agent.memory.backend.logDesignDecision(target, reason, alternatives)` : consigne une décision avec son "why"

### Via l'agent (constructeur)

```nim
let hub = newHubMemoryBackend("http://localhost:17471")
let agent = newAgent(
  name = "my_agent",
  provider = newOllamaProvider(),
  memoryBackend = hub,      # injecte le backend
  autoSave = true
)
```

## Contrat de continuité (hub)

Le hub impose un contrat strict : avant d'appeler `logInvocation` avec `strictContinuity=true`, il faut obligatoirement appeler `hasBeenDone` pour la même clé `(tool, target, args)`. Cela évite les actions "refaites" sans vérification préalable.

## Exemple : éviter de refaire une action

```nim
if not agent.memory.backend.hasBeenDone("Edit", "src/main.nim", args):
  let result = await agent.tools.callTool("Edit", args)
  agent.memory.backend.logAction(AgentActionRecord(
    tool: "Edit", target: "src/main.nim", args: args, result: result
  ))
else:
  echo "Action déjà effectuée — réutilisation du résultat précédent."
```

## Décisions de design

Toute décision architecturale doit être consignée avec :
- `target` : quoi (ex: "utiliser SQLite FTS5")
- `reason` : pourquoi (ex: "dépendance zéro, pas de serveur externe")
- `alternatives` : options envisagées et rejetées

Ces décisions sont automatiquement injectées dans le contexte LLM (`build_context`) pour éviter de "défaire" un design sans se souvenir du "why".

## Fallback

Si le hub n'est pas joignable (`isAvailable == false`), l'agent bascule automatiquement sur `LocalMemoryBackend` ou continue sans persistance. Le hub est **toujours optionnel**.
