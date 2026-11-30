## Chapitre 11 — Hooks : Instrumenter le cycle de vie

### 6.1. Les 6 hooks du cycle ReAct

Les `RuntimeHooks` sont des fonctions asynchrones optionnelles qui s'exécutent à des points précis du cycle ReAct. Elles permettent d'**observer, modifier, ou bloquer** le comportement de l'agent sans changer son code.

```nim
type
  RuntimeHooks* = ref object
    beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.}
    afterInference*:  proc(agent: Agent, response: Message): Future[void] {.async.}
    beforeToolCall*:  proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.}
    afterToolCall*:   proc(agent: Agent, toolName: string, result: string): Future[void] {.async.}
    onError*:         proc(agent: Agent, error: ref Exception): Future[void] {.async.}
    onCycleEnd*:      proc(agent: Agent, step: int, response: string): Future[void] {.async.}
```

**Tableau récapitulatif :

| Hook | Quand | Peut bloquer ? | Usage typique |
|------|-------|-----------------|---------------|
| `beforeInference` | Avant l'appel LLM | ✅ (retourne false) | Rate limiting, filtre de contenu |
| `afterInference` | Après la réponse LLM | ❌ | Logging, post-traitement |
| `beforeToolCall` | Avant exécution d'outil | ✅ (retourne false) | Sécurité, validation des args |
| `afterToolCall` | Après résultat d'outil | ❌ | Logging, audit |
| `onError` | Sur exception LLM | ❌ | Récupération, retry |
| `onCycleEnd` | Fin de chaque cycle | ❌ | Métriques, heartbeat |

### 6.2. Hook de sécurité : bloquer des outils dangereux

```nim
var blockedTools = ["rm_rf", "format_disk", "deploy_prod"]

let secureHooks = RuntimeHooks(
  beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
    if toolName in blockedTools:
      traceInfo(agent.name, "⚠️ Outil bloqué: " & toolName)
      return false  # Bloque l'exécution
    return true
)
```

### 6.3. Hook de traçage : logging personnalisé

```nim
let traceHooks = RuntimeHooks(
  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    let preview = if response.content.len > 100: response.content[0..<100] & "..."
                  else: response.content
    echo &"[{agent.name}] LLM→{preview}"
    if response.toolCalls.len > 0:
      for tc in response.toolCalls:
        echo &"[{agent.name}] 📎 Outil: {tc.name}({tc.arguments})"
    ,

  afterToolCall: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.} =
    echo &"[{agent.name}] ✅ {toolName}→{result[0..<min(50, result.len)]}"
)
```

### 6.4. Hook de métrique : compter les appels LLM

```nim
var
  llmCallCount = 0
  toolCallCount = 0
  totalResponseChars = 0

let metricsHooks = RuntimeHooks(
  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    inc llmCallCount
    totalResponseChars += response.content.len
  ,

  afterToolCall: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.} =
    inc toolCallCount
  ,

  onCycleEnd: proc(agent: Agent, step: int, response: string): Future[void] {.async.} =
    if response.len > 0:  # Réponse finale
      echo &"\n📊 Métriques: {llmCallCount} appels LLM, {toolCallCount} appels d'outils"
      echo &"📊 Total chars réponse: {totalResponseChars}"
)
```

### 6.5. Hook de transformation : modifier les réponses en vol

```nim
let frenchHooks = RuntimeHooks(
  afterInference: proc(agent: Agent, response: Message): Future[void] {.async.} =
    # Forcer les réponses en français
    # Note: on ne peut pas modifier response directement (c'est un let)
    # Mais on peut ajouter un message système incitatif
    if response.content.len > 0 and not response.content.contains({"é", "è", "à", "ou "}):
      agent.memory.addMessage(Message(role: System,
        content: "IMPORTANT: Réponds TOUJOURS en français."))
)
```

### 6.6. Hook onError : récupération gracieuse

```nim
let resilientHooks = RuntimeHooks(
  onError: proc(agent: Agent, error: ref Exception): Future[void] {.async.} =
    traceError(agent.name, "Erreur attrapée: " & error.msg)

    # Si erreur réseau, attendre et réessayer
    if "connection" in error.msg.toLowerAscii():
      traceInfo(agent.name, "Problème réseau — pause 5s...")
      await sleepAsync(5000)

    # Si erreur de clé, alerter l'utilisateur
    if "api key" in error.msg.toLowerAscii():
      traceError(agent.name, "⚠️ Clé API invalide ! Vérifiez votre configuration.")
)
```

### 6.7. Combiner les hooks — Orchestration avancée

Les hooks peuvent être combinés en créant un objet `RuntimeHooks` avec plusieurs fonctions. Mais que faire quand vous voulez **combiner** deux sets de hooks existants ?

```nim
proc composeHooks*(a, b: RuntimeHooks): RuntimeHooks =
  ## Combine deux sets de hooks. Les deux sont exécutés.
  ## Pour beforeInference/beforeToolCall: a ET b doivent retourner true.

  result = RuntimeHooks()

  if a.beforeInference != nil or b.beforeInference != nil:
    result.beforeInference = proc(agent: Agent, msgs: seq[Message]): Future[bool] {.async.} =
      if a.beforeInference != nil:
        if not await a.beforeInference(agent, msgs): return false
      if b.beforeInference != nil:
        if not await b.beforeInference(agent, msgs): return false
      return true

  if a.afterInference != nil or b.afterInference != nil:
    result.afterInference = proc(agent: Agent, response: Message): Future[void] {.async.} =
      if a.afterInference != nil: await a.afterInference(agent, response)
      if b.afterInference != nil: await b.afterInference(agent, response)

  # ... (même pattern pour les 4 autres hooks)

# Usage
let combined = composeHooks(secureHooks, metricsHooks)
let agent = newAgent("ProtectedAgent", provider, hooks = combined)
```

### 6.8. Améliorations proposées

1. **Priorité des hooks** : Un système de priorité numérique (0–100) pour contrôler l'ordre d'exécution quand plusieurs hooks sont composés.
2. **Hooks conditionnels** : Des hooks qui ne se déclenchent que si une condition est remplie :
```nim
hooks.beforeToolCall = whenTool("rm_*") do (agent, name, args) -> bool:
  echo "Tentative de suppression détectée !"
  return confirmFromUser()
```
3. **Hook middleware** : Un pattern middleware où chaque hook peut court-circuiter ou modifier la requête avant de la passer au suivant — similaire aux middlewares HTTP.
4. **Hook asynchrone avec timeout** : Chaque hook a un timeout configurable. Si un hook met trop longtemps, il est ignoré.
5. **Hook de replay** : Enregistrer tous les hooks appelés et leurs résultats pour pouvoir «rejouer» une session en mode debug.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Hooks de runtime (`src/agent.nim`)

#### Déclaration du type `RuntimeHooks` (lignes 28–43)

```nim
type
  RuntimeHooks* = ref object
    beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.}
    afterInference*: proc(agent: Agent, response: Message): Future[void] {.async.}
    beforeToolCall*: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.}
    afterToolCall*: proc(agent: Agent, toolName: string, result: string): Future[void] {.async.}
    onError*: proc(agent: Agent, error: ref Exception): Future[void] {.async.}
    onCycleEnd*: proc(agent: Agent, step: int, response: string): Future[void] {.async.}
```

**Notes de design :**
- `ref object` permet de partager le même objet hooks entre plusieurs agents. Modifier `agent.hooks.beforeInference` modifie la référence globale.
- Les hooks retournent `Future[bool]` pour `beforeInference` et `beforeToolCall` afin de **bloquer** l'action si nécessaire (retourne `false`).
- Tous les autres hooks retournent `Future[void]` car ils ne peuvent qu'observer, pas bloquer.

#### Points d'injection dans le cycle ReAct (agent.nim, lignes 210–266)

```nim
# 1. Avant l'appel LLM
if agent.hooks.beforeInference != nil:
  let shouldContinue = await agent.hooks.beforeInference(agent, context)
  if not shouldContinue:
    traceInfo(agent.name, "Inference blocked by hook")
    break                          # Arrête le cycle ReAct

# 2. Après réception de la réponse LLM
if agent.hooks.afterInference != nil:
  await agent.hooks.afterInference(agent, response)

# 3. Avant chaque appel d'outil
if agent.hooks.beforeToolCall != nil:
  let shouldCall = await agent.hooks.beforeToolCall(agent, tc.name, argsNode)
  if not shouldCall:
    traceInfo(agent.name, "Tool call blocked by hook: " & tc.name)
    continue                       # Passe à l'outil suivant

# 4. Après chaque appel d'outil
if agent.hooks.afterToolCall != nil:
  await agent.hooks.afterToolCall(agent, tc.name, result)

# 5. À chaque fin de cycle (même si maxSteps)
if agent.hooks.onCycleEnd != nil:
  await agent.hooks.onCycleEnd(agent, steps, finalResponse)
```

**Ordre d'exécution complète d'une étape ReAct :**
```
beforeInference → [SI false] → break
                → [SI true]  → provider.generate() → afterInference
                                                  → [SI toolCalls.len > 0]
                                                    → for chaque ToolCall:
                                                      beforeToolCall → [SI false] → continue
                                                                   → [SI true]  → callTool()
                                                                                → afterToolCall
                                                  → [SI réponse finale]
                                                    → memory.addMessage(response)
                                                    → isDone = true
→ onCycleEnd
```

#### Module `src/runtime/hooks.nim`

```nim
import ../agent
export Agent, RuntimeHooks
```

Ce module ne fait **rien** de son côté : il est uniquement un point d'import pratique. Tout le code de hooks vit dans `agent.nim` pour éviter les imports circulaires (`agent.nim` importe `runtime/hooks.nim`, et `runtime/hooks.nim` importerait `agent.nim` → cycle interdit par le compilateur).

### Idées d'amélioration (non implémentées)

- **Hook chain** : Actuellement un seul hook par type. Permettre une `seq[proc]` pour chaîner plusieurs observateurs sans les écraser.
- **Async hook timeout** : Si un hook bloque indéfiniment (par ex. appel réseau dans `beforeToolCall`), l'agent reste suspendu. Un timeout par hook empêcherait cela.
- **Hook metrics** : Mesurer le temps passé dans chaque hook pour détecter les ralentisseurs.



---

*Voir aussi : Chapitre 10 (Agent), Chapitre 12 (Cycle de vie), Chapitre 34 (Tracing).*
