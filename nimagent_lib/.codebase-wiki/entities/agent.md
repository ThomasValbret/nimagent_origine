---
id: agent
type: entity
last_updated: "2026-05-14"
---
# agent

> **Summary**: Moteur ReAct unifié, 6 hooks, compaction de contexte configurable, injection de compétences, configuration runtime opérationnelle, compteur de tokens pluggable.

## Location
`src/agent.nim`

---

## Pourquoi ReAct ? (Théorie)

Le cycle **ReAct** (Reasoning + Acting) est le cœur du SDK. Il combine deux fonctions cognitives :

1. **Reasoning** — L'agent raisonne sur l'objectif utilisateur, le contexte mémoire, et les outils disponibles.
2. **Acting** — L'agent exécute des actions concrètes (appels d'outils, manipulation de fichiers, etc.) et observe les résultats.

**Synergie avec Nim** : contrairement à un framework Python qui interprète du code à chaque appel, nimagent compile le cycle ReAct en binaire natif. Le loop est du code machine, pas du bytecode. Résultat : latence réduite, empreinte mémoire minime, déploiement sans runtime externe.

```
Utilisateur ──► buildContext ──► LLM ──► toolCall? ──► exécution ──► loop
                      ▲                                    │
                      └────────── mémoire ◄──────────────┘
```

---

## Construction

```nim
proc newAgent*(
  name: string,
  provider: LLMProvider,
  memory: MemoryHistory = nil,
  tools: ToolRegistry = nil,
  config: AgentConfig = defaultConfig(),
  hooks: RuntimeHooks = nil,
  skills: SkillManager = nil,
  forceJson: bool = false,
  autoSave: bool = false
): Agent
```

**Paramètres par défaut intelligents** : `nil` → instanciation automatique. `memory = nil` crée un `MemoryHistory` avec le `systemPrompt`. `tools = nil` crée un `ToolRegistry` vide. `autoSave = true` charge/sauvegarde automatiquement `<name>_memory.json`.

### Exemple minimal (4 lignes)
```nim
import nimagent
let provider = newOllamaProvider()
let agent = newAgent("Eve", provider)
echo waitFor agent.chat("Bonjour")
```

### Exemple avec skills injection
```nim
import nimagent
let provider = newOpenAIProvider(getApiKey("openai"))
let skills = newSkillManager("./skills")
let agent = newAgent("DevBot", provider, skills = skills)
# Les skills sont chargés au démarrage et injectés dans le system prompt
waitFor agent.chat("Review this PR")
```

### Exemple avec onError retry
```nim
import nimagent
var agent = newAgent("Resilient", provider)
agent.hooks.onError = proc(a: Agent, e: ref Exception) {.async.} =
  echo "[RETRY] Error: ", e.msg
  # Le hook ne bloque pas — il journalise. Le cycle ReAct continue
  # ou s'arrête selon maxSteps.
```

---

## Cycle ReAct (run/chat)

1. **Injection compétences** (`skills.getSkillPrompt()`) — ajoute les instructions de skills au prompt système
2. **Construction contexte** (`buildContext` avec RAG optionnel) — assemblage system prompt + historique + documents vectoriels
3. **Hook `beforeInference`** — peut bloquer l'inférence (retourne `false`)
4. **Appel LLM** (`provider.generate(messages, toolsSchema, forceJson)`) — HTTP async vers le provider
5. **Hook `afterInference`** — observation de la réponse, impossible de bloquer
6. **Si tool calls** — pour chaque outil:
   - Hook `beforeToolCall` (peut bloquer)
   - Exécution (`callTool`)
   - Hook `afterToolCall`
7. **Hook `onCycleEnd`** — post-traitement (sauvegarde, tracing, M6)
8. **Sauvegarde mémoire** si `autoSave`

### Exemple : cycle avec blocage de tool
```nim
agent.hooks.beforeToolCall = proc(a: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
  if toolName == "exec_bash":
    echo "[BLOCK] Execution interdite"
    return false
  return true
```

---

## Hooks

| Hook | Signature | Peut bloquer |
|------|-----------|--------------|
| beforeInference | `(Agent, seq[Message]) → Future[bool]` | ✅ Oui |
| afterInference | `(Agent, Message) → Future[void]` | ❌ Non |
| beforeToolCall | `(Agent, string, JsonNode) → Future[bool]` | ✅ Oui |
| afterToolCall | `(Agent, string, string) → Future[void]` | ❌ Non |
| onError | `(Agent, ref Exception) → Future[void]` | ❌ Non |
| onCycleEnd | `(Agent, int, string) → Future[void]` | ❌ Non |

### Exemple : hook chaînés (sécurité + logging)
```nim
var oldBefore = agent.hooks.beforeToolCall
agent.hooks.beforeToolCall = proc(a: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
  # 1. Hook existant (sécurité)
  if oldBefore != nil and not await oldBefore(a, toolName, args):
    return false
  # 2. Mon hook (logging fichier)
  writeFile("tool_log.txt", toolName & " " & $args & "\n", fmAppend)
  return true
```

---

## Compaction de contexte (compactContext)

### Quand ça déclenche
- Soit explicitement : `await agent.compactContext()`
- Soit automatiquement : tous les `compactEvery` pas, ou quand `totalTokens >= limit * compactThreshold`

### Comment ça marche
1. Compte les tokens (via `countTokens` du provider ou `TokenCounter`)
2. Si ≥ `compactThreshold * limit` (défaut 0.8 × 8192 = 6553 tokens), déclenche
3. Garde les `keepCount` derniers messages intacts (défaut 12)
4. Résume les messages plus anciens via un appel LLM supplémentaire
5. **Préservation des chaînes** : si le message le plus ancien gardé est un `Assistant` avec `toolCalls`, tous les `Tool` suivants sont conservés aussi

### Exemple before/after
```
Before (50 messages, max 20 via sliding window):
  [System] + [User] + [Assistant(tool)] + [Tool] + ... + [User] + [Assistant]

After compaction:
  [System + "Summary: ..."] + [User] + [Assistant]  (12 derniers messages)
```

### Configuration
```nim
var cfg = defaultConfig()
cfg.compactThreshold = 0.9   # Déclencher à 90% (plus tard, moins agressif)
cfg.keepCount = 20           # Garder 20 messages (plus de contexte récent)
let agent = newAgent("Long", provider, config = cfg)
```

---

## AgentConfig

```nim
type AgentConfig* = object
  maxSteps*: int            ## 10 — max boucles ReAct
  maxContextTokens*: int    ## 0 = auto-découverte via provider
  enableTracing*: bool      ## true — console + fichier
  compactEvery*: int        ## 10 — compaction auto tous les N pas
  systemPrompt*: string     ## "You are a helpful AI assistant."
  compactThreshold*: float  ## 0.8 — fraction limite pour déclencher
  keepCount*: int          ## 12 — messages récents conservés
  heartbeatMs*: int         ## 0 = désactivé
  autoSaveMemory*: bool     ## false — persistance JSON auto
  autoSavePath*: string     ## "agent_memory.json"
```

**Note** : le champ `model` a été **retiré** de `AgentConfig` (2026-05-14). Le modèle est géré par le provider via `cfgModel` → `provider.setModel()`.

---

## Configuration runtime (applyRuntimeConfig)

### Exemple complet avec les 5 features
```nim
let agent = newAgent("Runtime", provider)
agent.allowedRuntimeConfigs = {cfgSecurity, cfgModel, cfgProvider, cfgVision, cfgHeartbeat}

# Application d'une config JSON reçue via socket/fichier/stdin
let jsonConfig = %*{
  "securityLevel": "secStandard",
  "model": "gpt-4o",
  "enableVision": true,
  "provider": {
    "baseUrl": "http://localhost:11434/v1",
    "apiKey": "",
    "model": "llama3.2"
  },
  "heartbeatMs": 5000
}
agent.applyRuntimeConfig(jsonConfig)
```

### Features opérationnelles
| Feature | JSON key | Action |
|---------|----------|--------|
| cfgSecurity | `"securityLevel"` | `secNone`/`secStandard`/`secCognitif`/`secAlways` |
| cfgModel | `"model"` | `provider.setModel(newModel)` |
| cfgVision | `"enableVision"` | `modalities.incl/excl(modVision)` |
| cfgProvider | `"provider"` | `setBaseUrl()`, `setApiKey()`, `setModel()` |
| cfgHeartbeat | `"heartbeatMs"` | `config.heartbeatMs = value` |

---

## Particularités Nim

### Zero-cost async
Les `Future[T]` de Nim sont des state machines compilées, pas des coroutines interprétées. Pas de GIL, pas d'event loop Python. L'agent fait du vrai async natif.

### Compile-time macro expansion
`llmTool` génère le JSON Schema **à la compilation**. Le schema n'est pas construit au runtime. C'est du code machine fixe dans le binaire.

### Binaire natif standalone
`nim c -d:release src/Eve.nim` produit un ELF/mach-O/PE de ~2MB avec zéro dépendance runtime. L'agent est un processus autonome.

### Type safety
`Message`, `ToolCall`, `AgentConfig` sont des structs typées. Pas de dictionnaires Python sujets aux `KeyError`. Le compilateur vérifie tout.

---

## Risques
- `countTokens` approximatif (`len div 4`) si aucun `TokenCounter` custom n'est branché
- Pas de rate-limiting ni retry intégré dans `agent.run`
- `actualKeepCount` ajusté dynamiquement pour préserver les chaînes tool, mais le résumé LLM peut perdre de la nuance

## Évolution
- ✅ `cfgProvider` implémenté (2026-05-14)
- ✅ `cfgHarness` supprimé (2026-05-14)
- ✅ `compactThreshold` + `keepCount` externalisés (2026-05-14)
- ✅ `tokenCounter` pluggable ajouté (2026-05-14)
- ✅ `model` retiré de `AgentConfig` (2026-05-14)

---
*Last updated: 2026-05-14*
