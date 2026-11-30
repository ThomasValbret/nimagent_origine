## Chapitre 30 — Human-in-the-Loop — L'humain dans la boucle

### 25.1. Architecture HITL asynchrone

Le module `human_in_the_loop.nim` résout un problème fondamental des systèmes multi-agents : **comment un agent peut-il poser une question à un humain sans bloquer l'ensemble du swarm ?

La réponse est une architecture **promesse/résolution** :

```
┌───────────────────────────────────────────────────────────────┐
│                   Human-in-the-Loop                           │
│                                                               │
│  Agent: "J'ai besoin d'aide"                                  │
│    │                                                           │
│    ├── askHuman("Confirmez-vous la suppression ?")             │
│    │     │                                                     │
│    │     ├── 1. Crée une promesse (Future[string])            │
│    │     ├── 2. Publie sur "human.ask"                        │
│    │     └── 3. await la promesse (SUSPENDU)                  │
│    │                                                           │
│    ├── Pendant ce temps, les autres agents                    │
│    │   du swarm continuent à fonctionner !                    │
│    │                                                           │
│    └── [Terminal] L'humain tape sa réponse                    │
│          │                                                     │
│          └── 4. promise.complete("Oui")                       │
│                │                                               │
│                └── L'agent reprend instantanément !            │
│                    return "Oui"                                │
└───────────────────────────────────────────────────────────────┘
```

### 25.2. initHITL() — Brancher l'humain au bus

```nim
when not defined(useChronos):
  proc initHITL*(bus: EventBus)
```

`initHITL()` fait deux choses :

1. **Abonne un handler** au topic `"human.ask"` sur le bus
2. **Stocke le bus** dans une `threadvar` globale pour que l'outil `askHuman` puisse y accéder

Le handler intercepte les requêtes, affiche un prompt dans le terminal, lit la réponse avec `readLine()`, et **accomplit la promesse** — ce qui réveille instantanément l'agent en attente.

### 25.3. L'outil askHuman — Le LLM demande de l'aide

```nim
llmTool "Demande une information, une decision ou une validation a l'utilisateur humain.":
  proc askHuman(question: string): Future[string] {.async.} =
    if globalBus == nil:
      return "Erreur système : Aucun humain n'est connecté"

    nextAskId += 1
    let id = $nextAskId

    # Créer la promesse
    let promise = newFuture[string]("human_response_" & id)
    pendingAsks[id] = promise

    # Publier la demande
    globalBus.publish("human.ask", "Agent", question, %*{"id": id})

    # Attendre (sans bloquer les autres agents !)
    return await promise
```

**Mécanisme clé** : L'outil crée un `Future[string]` et l'enregistre dans une table globale (`pendingAsks`). Quand l'humain répond, le handler `initHITL` appelle `promise.complete(reponse)`, ce qui résout le `Future` et réveille l'agent.

### 25.4. Flux de communication asynchrone complet

```nim
import nimagent
import nimagent/swarm/[bus, actor, human_in_the_loop]

let bus = newEventBus()

# ─── Initialiser HITL ───
initHITL(bus)

# ─── Agent avec outil askHuman ───
let tools = newToolRegistry()
tools.register(askHumanTool())  # Généré par llmTool dans human_in_the_loop.nim

let agent = newAgent(
  name = "CautiousAgent",
  provider = newOllamaProvider(model = "llama3.2"),
  tools = tools,
  config = AgentConfig(
    maxSteps: 20,
    systemPrompt: "Tu es un assistant prudent. Avant chaque action irréversible, demande confirmation à l'humain avec askHuman."
  )
)

# ─── Acteur qui écoute les tâches ───
let actor = newSwarmActor(agent, bus, @["task"], "result")
actor.start()

# ─── Abonnement au résultat ───
bus.subscribe("result", proc(msg: SwarmMessage): Future[void] {.async.} =
  echo "Résultat: " & msg.content
)

# ─── Envoi d'une tâche ───
bus.publish("task", "System", "Supprime les fichiers temporaires du répertoire /tmp/workspace")
# L'agent va appeler askHuman("Voulez-vous vraiment supprimer les fichiers ?")
# L'humain voit le prompt dans le terminal et répond
# L'agent poursuit en fonction de la réponse
```

### 25.5. Mode Chronos — Placeholder

Quand `defined(useChronos)`, le HITL fournit un placeholder qui retourne un message d'erreur au lieu de vraie interaction :

```nim
# Mode Chronos
proc initHITL*(bus: EventBus) =
  echo "[HITL] Mode Chronos - Non implémenté"

llmTool "Demande une information (placeholder).":
  proc askHuman(question: string): Future[string] {.async.} =
    await sleepAsync(100.milliseconds)
    return "[HITL] Mode Chronos - Non disponible"
```

C'est une limitation connue : Chronos impose `raises: []` sur les closures, ce qui est incompatible avec le pattern `readLine()` de la version asyncdispatch.

### 25.6. HITL multi-canal — Au-delà du terminal

Le pattern HITL n'est pas limité au terminal. Vous pouvez créer des handlers pour d'autres canaux :

**HITL Slack/Discord :

```nim
proc initSlackHITL*(bus: EventBus, webhookUrl: string) =
  bus.subscribe("human.ask", proc(msg: SwarmMessage): Future[void] {.async.} =
    # 1. Envoyer la question sur Slack
    let payload = %*{"text": "🤖 " & msg.sender & " demande: " & msg.content}
    # await postJson(webhookUrl, payload)  # Implementation HTTP
    
    # 2. Poller les réponses (ou utiliser un webhook entrant)
    # 3. Accomplir la promesse avec la réponse
  )
```

**HITL Web UI :

```nim
proc initWebHITL*(bus: EventBus) =
  # Handler qui pousse les questions vers une WebSocket
  # et écoute les retours sur une autre WebSocket
  bus.subscribe("human.ask", proc(msg: SwarmMessage): Future[void] {.async.} =
    let id = msg.metadata["id"].getStr()
    # Envoyer via WebSocket au dashboard
    # Quand la réponse arrive, l'accomplir
  )
```

### 25.7. Améliorations proposées

1. **HITL Chronos** : Implémenter un HITL compatible Chronos en utilisant `chronos.stream.transport` au lieu de `readLine()`, avec un canal de communication non bloquant.

2. **HITL timeout** : Ajouter un délai maximum d'attente. Si l'humain ne répond pas dans les N secondes, l'outil retourne un message par défaut :

```nim
llmTool "Demande avec timeout":
  proc askHumanTimed(question: string, timeoutSec: int = 30): Future[string] {.async.} =
    # await avec race: ask ou sleep
    ...
```

3. **HITL batch** : Grouper plusieurs questions en une seule intervention humaine (5 questions → 1 prompt au lieu de 5).

4. **Multi-humain HITL** : Supporter plusieurs humains simultanés avec routage par rôle (admin pour les opérations critiques, reviewer pour le contenu, etc.).

5. **HITL avec vote** : Quand plusieurs humains sont disponibles, attendre une majorité de réponses avant de continuer (pattern consensus).

6. **Audit trail HITL** : Logger chaque intervention humaine (question, réponse, timestamp) pour la conformité et le débogage.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Human in the Loop (`src/swarm/human_in_the_loop.nim`)

#### Le mécanisme de promesse async (`pendingAsks`)

```nim
when not defined(useChronos):   ## Asyncdispatch uniquement
  var pendingAsks {.threadvar.}: Table[string, Future[string]]
  var globalBus {.threadvar.}: EventBus
  var nextAskId {.threadvar.}: int

  proc initHITL*(bus: EventBus) =
    globalBus = bus
    pendingAsks = initTable[string, Future[string]]()

    bus.subscribe("human.ask", proc(msg: SwarmMessage): Future[void] {.async.} =
      echo "\n========================================="
      echo "👨‍💻 [INTERVENTION REQUISE par ", msg.sender, "]"
      echo "Question : ", msg.content
      stdout.write("> Ta réponse : ")
      stdout.flushFile()
      let reponse = stdin.readLine()

      if msg.metadata.hasKey("id"):
        let id = msg.metadata["id"].getStr()
        if pendingAsks.hasKey(id):
          pendingAsks[id].complete(reponse)   ## ← Réveille l'agent suspendu !
          pendingAsks.del(id)
    )
```

**Le pattern "Future as a Promise" :**  
Quand l'outil `askHuman` est appelé, il crée une `Future[string]` via `newFuture[string]()` et l'enregistre dans `pendingAsks`. Puis il `return await promise` — l'exécution s'arrête là.  
Quand l'humain répond, `pendingAsks[id].complete(reponse)` réveille la Future. L'agent reprend exactement où il s'était arrêté.

**Pourquoi `threadvar` ?**  
`pendingAsks` est une variable locale au thread (`threadvar`). Cela garantit que si vous lancez plusieurs agents dans des threads différents, chacun a son propre registre de questions en attente. En mode single-thread, c'est équivalent à une variable globale.

#### L'outil `askHuman`

```nim
llmTool "Demande une information, une decision ou une validation a l'utilisateur humain.":
  proc askHuman(question: string): Future[string] {.async.} =
    if globalBus == nil:
      return "Erreur système : Aucun humain n'est connecté."

    nextAskId += 1
    let id = $nextAskId
    let promise = newFuture[string]("human_response_" & id)
    pendingAsks[id] = promise

    globalBus.publish("human.ask", "Agent", question, %*{"id": id})

    return await promise    ## ← Suspension jusqu'à réponse humaine
```

**Point de vigilance : pas de timeout**  
Si l'humain ne répond jamais, la `Future` reste suspendue éternellement. L'agent reste bloqué sur `await promise`. Il faudrait un mécanisme de timeout (via `withTimeout`) pour éviter les agents zombies.

### Idées d'amélioration (non implémentées)

- **Timeout configurable** : `await withTimeout(promise, 60_000)` — si l'humain ne répond pas dans 60s, retourner une erreur.
- **Multi-humain** : Routage par rôle (`human.admin`, `human.reviewer`) selon la nature de la question.
- **Batching** : Grouper 5 questions en une seule intervention, au lieu de 5 prompts séparés.
- **Interface web HITL** : Remplacer `stdin.readLine()` par une interface web (WebSocket) pour permettre l'intervention à distance.



---

*Voir aussi : Chapitre 29 (SwarmActor), Chapitre 31 (SwarmNode), Chapitre 32 (Patterns).*
