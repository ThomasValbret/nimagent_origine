# Chapter 63 – Troubleshooting FAQ

## 🎓 Guide du débutant

Ce chapitre liste les problèmes les plus courants et leurs solutions.

---

## Compilation et build

### "Error: undeclared identifier: 'async'"

**Cause** : Vous utilisez `async` sans importer le module async.

**Solution** :

```nim
import nimagent/utils/async_compat  ## Pas juste std/asyncdispatch
```

La couche `async_compat` résout la différence entre Chronos et asyncdispatch.

---

### "Error: cannot open file: chronos"

**Cause** : Vous compilez avec `-d:useChronos` mais Chronos n'est pas installé.

**Solution** :

```bash
# Option 1 : Installer Chronos
nimble install chronos

# Option 2 : Compiler sans le flag
nim c -o:bin/agent src/main.nim  ## Pas -d:useChronos
```

---

### "Error: type mismatch: got 'string' for 'JsonNode'"

**Cause** : En mode `-d:useJsony`, `JsonNode` est redéfini comme `string`. Le code qui utilise `json["key"]` ne compile plus.

**Solution** : En mode jsony, utilisez les types Nim natifs et la sérialisation directe :

```nim
when defined(useJsony):
  let data = parseJson(rawString)  ## data est un string
  ## Utilisez jsony pour parser directement en type Nim
else:
  let json = parseJson(rawString)  ## JsonNode
  echo json["key"].getStr()
```

---

## Fournisseurs LLM

### "Connection refused" avec Ollama

**Cause** : Ollama ne tourne pas ou écoute sur un autre port.

**Solution** :

```bash
# Vérifier si Ollama tourne
curl http://localhost:11434/api/tags

# Si erreur, démarrer Ollama
ollama serve

# Vérifier que le modèle est installé
ollama pull llama3.2:3b
```

---

### "Model not found" avec Ollama

**Cause** : Le modèle spécifié n'est pas téléchargé.

**Solution** :

```bash
ollama list  ## Liste les modèles disponibles
ollama pull llama3.2:3b  ## Télécharge le modèle
```

---

### "Invalid API key" avec OpenAI

**Cause** : La clé API est manquante, invalide, ou a expiré.

**Solution** :

```nim
let key = getApiKey("openai")  ## Vérifie la variable d'environnement OPENAI_API_KEY
assert key.len > 0, "Clé API manquante"
```

Ou définissez la variable d'environnement :

```bash
export OPENAI_API_KEY="sk-..."
```

---

### "Timeout" sur les requêtes LLM

**Cause** : Le LLM met trop de temps à répondre (modèle lent, réseau saturé).

**Solution** : Utilisez le module `resilience` avec un timeout plus long :

```nim
let client = newResilientHttpClient(
  maxRetries = 3,
  baseDelayMs = 1000,  ## 1s entre tentatives
  timeoutMs = 30000     ## 30s au lieu de 10s par défaut
)
```

---

## Outils

### "My agent ignores tools"

**Cause** : Le `toolsSchema` n'est pas passé à `generate()`.

**Solution** :

```nim
let schema = registry.getToolsSchema()
let response = await provider.generate(messages, toolsSchema = schema)
## Pas : await provider.generate(messages)  ## Sans toolsSchema, le LLM ne voit pas les outils
```

---

### "Tool call fails with 'unknown tool'"

**Cause** : L'outil est enregistré dans le registre mais le nom ne correspond pas à celui généré par le LLM.

**Solution** : Vérifiez que le nom de l'outil dans `{.llmTool.}` correspond exactement :

```nim
proc myTool*(x: int): string {.llmTool.} =
  ## Le nom est "my_tool" (snake_case automatique)
  ...

## Le LLM générera : {"name": "my_tool"}
## Le registre doit avoir : registry.tools["my_tool"]
```

---

### "Tool returns nil"

**Cause** : La procédure de l'outil n'a pas de valeur de retour explicite.

**Solution** : Utilisez `result =` ou `return` :

```nim
proc add*(a, b: int): string {.llmTool.} =
  result = $(a + b)  ## Obligatoire
```

---

## Mémoire

### "Memory not persisting between runs"

**Cause** : `saveToDisk` n'est pas appelé, ou le fichier n'est pas rechargé.

**Solution** :

```nim
# À la fin de la session
agent.memory.saveToDisk("session.json")

# Au démarrage suivant
let loaded = loadHistoryFromDisk("session.json")
agent.memory = loaded
```

---

### "Agent forgets after 10 messages"

**Cause** : Le sliding window de `MemoryHistory` est limité (par défaut 4000 tokens).

**Solution** : Augmentez `max_context_tokens` :

```nim
let agent = initAgent(
  provider = ...,
  systemPrompt = ...,
  max_context_tokens = 8000  ## Au lieu de 4000
)
```

Ou utilisez `compactContext` pour résumer les anciens messages.

---

## Swarm

### "Swarm messages not received"

**Cause** : Le topic de publication ne correspond pas au topic d'abonnement.

**Solution** : Vérifiez l'exactitude des noms de topics :

```nim
await bus.publish(SwarmMessage(topic: "task.done", ...))

bus.subscribe("task.done") do(msg: SwarmMessage):  ## Doit matcher exactement
  echo "Reçu !"
```

---

### "EventBus crashes with nil pointer"

**Cause** : Un subscriber a été supprimé mais le bus essaie encore de lui envoyer un message.

**Solution** : Vérifiez que les subscribers ne sont pas `nil` avant d'appeler :

```nim
proc publish*(bus: EventBus, msg: SwarmMessage) {.async.} =
  for sub in bus.subscribers.getOrDefault(msg.topic):
    if sub.handler != nil:  ## Vérification nil
      await sub.handler(msg)
```

---

## Harness

### "Dashboard not accessible on port 8080"

**Cause** : Le port est occupé par un autre service.

**Solution** : Le dashboard essaie automatiquement les ports 8080–8089. Vérifiez quels ports sont libres :

```bash
lsof -i :8080  ## Linux/macOS
netstat -an | findstr 8080  ## Windows
```

Ou démarrez le dashboard sur un port spécifique :

```nim
await startDashboardServer(harness, initialPort = 9090)
```

---

### "M4 stop triggers too often"

**Cause** : Les seuils de fatigue/stress sont trop bas pour votre cas d'usage.

**Solution** : Ajustez les seuils du SafetyInvariant :

```nim
safety.max_fatigue = 0.99   ## Au lieu de 0.95
safety.max_stress = 0.95    ## Au lieu de 0.9
```

---

### "Harness cycle_count stays at 0"

**Cause** : Le harness n'est pas intégré au cycle ReAct de l'agent.

**Solution** : Connectez le harness au hook `beforeInference` :

```nim
agent.hooks.beforeInference = proc(agent: Agent, messages: seq[Message]) {.async.} =
  harness.cycle_count += 1
  harness.updateVars(agent.memory.getLastMessages())
```

---

## Sécurité

### "Action validator blocks everything"

**Cause** : Le niveau `slParanoid` est trop restrictif.

**Solution** : Baissez le niveau :

```nim
var safety = initSafetyInvariant(level = slStandard)
## Pas slParanoid sauf si vous êtes en environnement hostile
```

---

### "Cannot validate JSON schema"

**Cause** : Le schéma JSON de l'outil est invalide ou incomplet.

**Solution** : Vérifiez que tous les champs `required` sont présents dans les arguments :

```nim
let schema = %*{
  "type": "object",
  "properties": {
    "x": {"type": "integer"},
    "y": {"type": "integer"}
  },
  "required": ["x", "y"]  ## Si le LLM omet 'y', validation échoue
}
```

---

## Performance

### "Agent is slow"

**Cause** : Le LLM est lent, ou le contexte est trop long.

**Solutions** :

1. **Raccourcir le contexte** : `agent.compactContext()`
2. **Utiliser un modèle plus rapide** : `llama3.2:3b` au lieu de `llama3.3:70b`
3. **Activer le streaming** : Si le provider le supporte
4. **Vérifier les timeouts** : `resilience/http_client.nim`

---

### "High memory usage"

**Cause** : Les embeddings vectoriels ou l'historique des messages consomment de la RAM.

**Solutions** :

1. **Limiter la taille du vector store** : `store.pruneOld(threshold = 1000)`
2. **Sauvegarder régulièrement** : `memory.saveToDisk()` puis `memory.clear()`
3. **Utiliser des embeddings plus petits** : 384-d au lieu de 1536-d

---

## Cross-cutting

### "Build fails on Windows"

**Cause** : Certaines dépendances POSIX ne sont pas disponibles sur Windows.

**Solution** : Vérifiez les blocks `when defined(posix)` :

```nim
when defined(posix):
  import std/posix
## Ce code est ignoré sur Windows
```

Compilez avec le flag Windows :

```bash
nim c -d:windows -o:bin/agent.exe src/main.nim
```

---

### "Build fails on macOS with Chronos"

**Cause** : Chronos utilise des appels système spécifiques à Linux.

**Solution** : Utilisez asyncdispatch sur macOS :

```bash
nim c -o:bin/agent src/main.nim  ## Pas -d:useChronos sur macOS
```

---

*Ce FAQ est alimenté par les retours de la communauté. Si vous rencontrez un problème non listé ici, consultez les chapitres spécialisés correspondants.*

---

*Voir aussi : Chapitre 62 (Démarrage en 5 minutes), Chapitre 61 (Quick Reference Card), Chapitre 34 (Tracing/erreurs).*