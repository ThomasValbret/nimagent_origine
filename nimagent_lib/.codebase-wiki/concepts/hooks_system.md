---
id: hooks_system
type: concept
last_updated: "2026-05-14"
---
# hooks_system

> Système de hooks runtime du SDK nimagent — interception AOP-style, chaînage, et ordre d'activation critique.

---

## Théorie : Pourquoi des hooks ?

Les hooks sont inspirés de la **programmation orientée aspects (AOP)** : séparer les préoccupations transversales (sécurité, logging, tracing) du code métier principal (cycle ReAct).

**Avantages** :
- **Modularité** : sécurité, harnais, swarm sont des modules indépendants qui s'insèrent via hooks
- **Testabilité** : on peut tester le cycle ReAct sans sécurité, puis tester la sécurité sans cycle
- **Composabilité** : plusieurs couches peuvent coexister via chaînage

**Inconvénient** : l'ordre d'activation compte. Le dernier hook activé intercepte en premier.

---

## Ordre d'activation (⚠️ conflits)

```
Activation order (last = intercepts first):

1. agent_profiles.setupProfile        (bas niveau)
2. memory/letta.enableLetta           (auto-édition mémoire)
3. swarm/swarm_tools.enableSwarm      (multi-agents)
4. harness/integration.enableHarness    (cognition active)
5. agent.enableSecurity               (validation technique)

Execution order when beforeToolCall fires:
    security.hook ──► harness.hook ──► swarm.hook ──► letta.hook ──► profile.hook
         │
         ▼
    (first to intercept)
```

**Règle** : la sécurité doit être **dernière** activée pour qu'elle intercepte en premier. Si le harnais est activé après la sécurité, la sécurité SDK est écrasée (le harnais gère sa propre sécurité cognitive).

---

## Exemple : chaînage de hooks

### Security + Logging + Custom
```nim
# 1. Sécurité (activée en premier)
agent.enableSecurity(secStandard)

# 2. Logging personnalisé (activé après)
var oldBefore = agent.hooks.beforeToolCall
agent.hooks.beforeToolCall = proc(a: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
  # 2a. Mon hook (logging)
  writeFile("audit.log", $epochTime() & " " & toolName & "\n")
  # 2b. Appel du hook précédent (sécurité)
  if oldBefore != nil:
    return await oldBefore(a, toolName, args)
  return true
```

**Ordre d'exécution** : `logging` → `sécurité` → exécution tool.

---

## Exemple : hook custom de tracing

```nim
agent.hooks.beforeInference = proc(a: Agent, messages: seq[Message]): Future[bool] {.async.} =
  echo "[TRACE] Inference with ", messages.len, " messages"
  return true

agent.hooks.afterToolCall = proc(a: Agent, toolName: string, result: string): Future[void] {.async.} =
  echo "[TRACE] Tool ", toolName, " returned ", result.len, " chars"
```

---

## Avertissement : remplacement sauvage

```nim
# ❌ MAUVAIS : écrase tous les hooks précédents
agent.hooks.beforeToolCall = proc(...) = ...

# ✅ BON : chaîne avec l'ancien
let old = agent.hooks.beforeToolCall
agent.hooks.beforeToolCall = proc(...) =
  if old != nil and not await old(...): return false
  ...
```

---

## Hook types et leurs cas d'usage

| Hook | Usage typique |
|------|---------------|
| beforeInference | Filtrage de prompt, injection RAG, cache |
| afterInference | Logging, métriques, modification réponse |
| beforeToolCall | Sécurité, validation, rate limiting |
| afterToolCall | Mise à jour mémoire, tracing, side effects |
| onError | Retry, alerte, fallback |
| onCycleEnd | Sauvegarde, compaction, M6 encoding |

---

## Évolution
- ✅ Système de hooks stable depuis la création
- 🟡 Pas de mécanisme de "désactivation propre" (restauration automatique)

---
*Last updated: 2026-05-14*
