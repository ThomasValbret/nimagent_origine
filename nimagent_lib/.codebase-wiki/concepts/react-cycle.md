---
id: react_cycle
type: concept
last_updated: "2026-05-14"
---
# react_cycle

> Cycle ReAct (Reasoning + Acting) du SDK nimagent — machine à états, transitions, et gestion d'erreurs.

---

## Théorie : Machine à états ReAct

Le cycle ReAct n'est pas un simple `while` — c'est une **machine à états** avec 4 états principaux :

```
┌──────────┐    buildContext     ┌──────────┐
│  IDLE    │ ──────────────────► │ INFER    │
└──────────┘                     └──────────┘
     ▲                                 │
     │                                 │ generate()
     │                                 ▼
     │                            ┌──────────┐
     │         toolCalls?          │ DECIDE   │
     │    ┌─────────────────────► └──────────┘
     │    │ yes                          │ no
     │    │                              ▼
     │    │                         ┌──────────┐
     │    │                         │  DONE    │
     │    │                         └──────────┘
     │    │                              │
     │    ▼                              │
     │ ┌──────────┐   result string   ┌──┘
     └─┤  EXEC    │ ◄───────────────┘
       └──────────┘
```

**Transitions** :
1. `IDLE → INFER` : construction du contexte (system + historique + RAG)
2. `INFER → DECIDE` : réponse LLM analysée (contenu texte + toolCalls)
3. `DECIDE → DONE` : pas de tool call → réponse finale
4. `DECIDE → EXEC` : tool call détecté → exécution
5. `EXEC → IDLE` : résultat ajouté à l'historique → boucle

---

## Cycle détaillé

### Étape 1 : buildContext
```nim
var ctx = agent.memory.buildContext(ragContext)
# ctx = [System(RAG)] + [User msg] + [historique]
```

### Étape 2 : Inference
```nim
let response = await agent.provider.generate(ctx, toolsSchema)
# response.content = texte de l'assistant
# response.toolCalls = seq[ToolCall] (peut être vide)
```

### Étape 3 : Décision
```nim
if response.toolCalls.len == 0:
  # Pas d'outil → réponse finale
  return response.content
else:
  # Tool call détecté → exécution
  for tc in response.toolCalls:
    let result = await agent.tools.callTool(tc.name, tc.arguments)
    agent.memory.addMessage(Message(role: Tool, content: result, toolCallId: tc.id))
```

### Étape 4 : Boucle
La boucle continue jusqu'à :
- Réponse finale (pas de tool call)
- `maxSteps` atteint
- Erreur non récupérable

---

## Exemple : chat simple (pas d'outils)

```
Tour 1 :
  User: "Hello"
  Assistant: "Hi! How can I help?"
  → DONE (pas de tool call)
```

## Exemple : multi-turn avec outils

```
Tour 1 :
  User: "What is 2+3?"
  Assistant: tool_call(calc, {a:2, b:3})
  → EXEC → result "5"

Tour 2 :
  User: (implicit, via tool result)
  Assistant: "The answer is 5"
  → DONE
```

---

## maxSteps — Limite de sécurité

```nim
agent.config.maxSteps = 10
```

Si l'agent boucle infiniment (ex: outil qui retourne toujours une erreur, LLM qui demande toujours un autre outil), `maxSteps` arrête le cycle :

```
[Limit reached after 10 steps]
```

**Usage** : empêcher les dépenses API infinies et les boucles de réflexion.

---

## Gestion d'erreurs dans le cycle

### Erreur provider (network down)
```
INFER ──► generate() raise IOError
    │
    └──► onError hook ──► log
    │
    └──► catch ──► return "Error: network down"
```

### Erreur outil (crash action)
```
EXEC ──► callTool raise ValueError
    │
    └──► catch ──► result = "Error executing tool 'X': ..."
    │
    └──► message Tool avec l'erreur ──► boucle continue
```

### Hook bloquant
```
DECIDE ──► beforeToolCall return false
    │
    └──► Tool non exécuté
    │
    └──► message Tool = "Tool blocked by hook"
```

---

## Compaction pendant le cycle

Si `compactEvery > 0` et que le step est un multiple de `compactEvery` :
```
EXEC ──► compactContext() ──► résumé des anciens messages ──► boucle
```

Cela permet des cycles très longs sans dépasser la fenêtre de contexte.

---

## Évolution
- ✅ Cycle stable depuis la création du SDK
- 🟡 Pas de retry automatique en cas d'erreur réseau
- 🟡 Pas de circuit-breaker en cas d'erreurs répétées

---
*Last updated: 2026-05-14*
