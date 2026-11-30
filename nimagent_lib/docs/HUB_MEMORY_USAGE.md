# Manuel d'utilisation — Memory Hub dans nimagent_lib

## Vue d'ensemble

La bibliothèque `nimagent_lib` intègre un backend mémoire polymorphe qui permet aux agents de persister leurs actions, d'éviter les actions redondantes (idempotence), de rappeler le contexte passé et de consigner les décisions de design avec justification. Le hub mémoire est **toujours optionnel** — l'agent fonctionne sans serveur externe.

---

## 1. Architecture des backends

Trois modes de persistance coexistent :

| Backend | Usage | Dépendances |
|---------|-------|-------------|
| `nil` | Aucune persistance (comportement par défaut) | Aucune |
| `LocalMemoryBackend` | Fichiers JSON/JSONL locaux | `std/os`, `std/json` |
| `HubMemoryBackend` | Client HTTP vers Synaptex-DeepHub | `utils/http_compat` |

---

## 2. Utilisation basique — sans hub

### Création d'un agent sans persistance

```nim
import nimagent

let agent = newAgent(
  name = "assistant",
  provider = newOllamaProvider(),
  autoSave = false
)
```

### Persistance locale uniquement (autoSave)

```nim
let agent = newAgent(
  name = "assistant",
  provider = newOllamaProvider(),
  autoSave = true
  # Crée automatiquement assistant_memory.json
)
```

---

## 3. Backend local (LocalMemoryBackend)

### Création et injection

```nim
import nimagent

let backend = newLocalMemoryBackend(
  prefix = "mon_agent",
  basePath = "./memoires"
)

let agent = newAgent(
  name = "mon_agent",
  provider = newOllamaProvider(),
  memoryBackend = backend,
  autoSave = true
)
```

### Fichiers créés

```
./memoires/
  mon_agent_memory.json       # Snapshot des messages
  mon_agent_actions.jsonl     # Log des actions (une ligne JSON par action)
```

### API du backend local

```nim
# Vérifier si une action a déjà été faite
if not backend.hasBeenDone("Edit", "src/main.nim", "{\"content\":\"...\"}"):
  let result = await agent.tools.callTool("Edit", args)
  backend.logAction(AgentActionRecord(
    tool: "Edit",
    target: "src/main.nim",
    args: args,
    result: result,
    objective: "corriger le bug #42"
  ))

# Rappeler le contexte lié à un objectif
let ctx = backend.recallContext("bug #42", limit=5)
for c in ctx:
  echo c  # "Edit → src/main.nim | fichier modifié"

# Consigner une décision de design
backend.logDesignDecision(
  target = "Utiliser SQLite pour le cache",
  reason = "Dépendance zéro, pas de serveur externe",
  alternativesConsidered = @["Redis", "Memcached"]
)
```

---

## 4. Backend hub (HubMemoryBackend)

### Prérequis

Le hub mémoire doit être démarré :

```bash
cd /home/quentin/memory
nim c -r src/http_server.nim  # ou daemonisé
```

Par défaut le hub écoute sur `http://localhost:17471`.

### Création et injection

```nim
import nimagent

let hub = newHubMemoryBackend(
  url = "http://localhost:17471",
  ownerRef = "agent-001",
  scope = "session"
)

if hub.isAvailable:
  let agent = newAgent(
    name = "agent_001",
    provider = newOllamaProvider(),
    memoryBackend = hub,
    autoSave = true
  )
else:
  echo "Hub injoignable — bascule sur LocalMemoryBackend"
  let fallback = newLocalMemoryBackend("agent_001")
  let agent = newAgent(
    name = "agent_001",
    provider = newOllamaProvider(),
    memoryBackend = fallback
  )
```

### API du backend hub

Identique au backend local :

```nim
hub.logAction(AgentActionRecord(...))
let done = hub.hasBeenDone("Read", "/path", args)
let ctx = hub.recallContext("objectif", limit=5)
hub.logDesignDecision(target, reason, alternatives)
```

Le hub expose en plus :
- **Recherche hybride** (lexicale + vectorielle)
- **Mémoire prospective** (intentions et alertes)
- **Bus swarm** (synchronisation inter-agent)
- **Registre d'invocation** avec contrat de continuité

### Contrat de continuité (hub)

Avant d'appeler `logInvocation` avec `strictContinuity=true`, il faut obligatoirement appeler `hasBeenDone` pour la même clé `(tool, target, args)` :

```nim
discard hub.hasBeenDone("Write", "/tmp/fichier.txt")
hub.logAction(AgentActionRecord(
  tool: "Write",
  target: "/tmp/fichier.txt",
  args: "",
  result: "écrit"
))
```

Si cette règle est violée, le hub trace une erreur `continuity_contract_violation`.

---

## 5. Auto-logging des actions

Quand un backend est attaché à `agent.memory.backend`, **chaque appel d'outil est automatiquement logué** par l'agent après exécution (dans `agent.nim:run`). Le développeur n'a pas besoin d'appeler `logAction` manuellement dans le corps de l'agent.

Les champs logués automatiquement :
- `tool` : nom de l'outil
- `args` : arguments JSON
- `result` : résultat textuel
- `timestamp` : epochTime()

Les champs à compléter manuellement si besoin :
- `target` : fichier/cible concerné
- `objective` : objectif de haut niveau

---

## 6. Rappel de contexte (recallContext)

Avant d'exécuter une tâche, l'agent peut interroger son backend pour savoir ce qui a déjà été fait dans un domaine similaire :

```nim
let antécédents = agent.memory.backend.recallContext(
  "implémenter la recherche vectorielle",
  limit = 3
)

if antécédents.len > 0:
  echo "Déjà exploré :"
  for a in antécédents:
    echo a
```

Cela évite de refaire des recherches, des lectures de fichiers ou des modifications déjà effectuées.

---

## 7. Décisions de design (logDesignDecision)

Toute décision architecturale doit être consignée avec :
- **target** : quoi (ex: "utiliser FTS5")
- **reason** : pourquoi (ex: "zéro dépendance")
- **alternativesConsidered** : options rejetées et pourquoi

Ces décisions sont automatiquement injectées dans le contexte LLM (`build_context`) pour éviter de "défaire" un design sans se souvenir du "why".

```nim
agent.memory.backend.logDesignDecision(
  target = "Architecture segmentée pour la mémoire",
  reason = "Isolation des domaines, traçabilité, promotion automatique",
  alternativesConsidered = @["Monolithe JSON", "Base relationnelle classique"]
)
```

---

## 8. Skill injection

Le fichier `skills/agent.memory_sync.md` est chargé automatiquement par le `SkillManager`. Il informe le LLM de :
- L'existence du backend mémoire
- La nécessité de vérifier `hasBeenDone` avant de refaire
- La procédure `logDesignDecision`
- Le fallback local si le hub est offline

---

## 9. Compilation conditionnelle

Le harnais cognitif (`-d:withHarness`) n'est **pas modifié** par cette intégration. Les modules backend compilent indépendamment :

```bash
# Sans harnais, sans hub
nim c src/nimagent.nim

# Avec harnais (option existante)
nim c -d:withHarness src/nimagent.nim

# Test du backend hub isolé
nim c tests/test_hub_backend.nim
```

---

## 10. Résumé des types publics

```nim
type
  MemoryBackend* = ref object of RootObj
  AgentActionRecord* = object
    timestamp*, tool*, target*, args*, result*, objective*: string

  LocalMemoryBackend* = ref object of MemoryBackend
  HubMemoryBackend* = ref object of MemoryBackend

proc newLocalMemoryBackend*(prefix, basePath: string): LocalMemoryBackend
proc newHubMemoryBackend*(url, ownerRef, scope: string): HubMemoryBackend

method isAvailable*(b: MemoryBackend): bool
method logAction*(b: MemoryBackend, rec: AgentActionRecord)
method hasBeenDone*(b: MemoryBackend, tool, target, args: string): bool
method recallContext*(b: MemoryBackend, objective: string, limit: int): seq[string]
method logDesignDecision*(b: MemoryBackend, target, reason: string, alternatives: seq[string])
method saveMessages*(b: MemoryBackend, agentName: string, data: JsonNode)
method loadMessages*(b: MemoryBackend, agentName: string): JsonNode
```
