## Chapitre 28 — EventBus — Le système nerveux du swarm

### 23.1. SwarmMessage, MessageHandler — Les neurones

L'EventBus est l'architecture Pub/Sub au cœur du swarm. Il permet aux agents de communiquer **sans se connaître** — un agent publie, les abonnés reçoivent.

**SwarmMessage** — L'unité de communication :

```nim
type SwarmMessage* = object
  topic*: string       # Canal de communication (ex: "task.research")
  sender*: string      # Qui envoie (nom de l'agent)
  content*: string     # Le contenu principal (prompt, résultat, question)
  metadata*: JsonNode  # Données structurées optionnelles
```

**MessageHandler** — Le type de la callback :

```nim
type MessageHandler* = proc(msg: SwarmMessage): Future[void] {.closure.}
```

Chaque handler est une closure asynchrone qui reçoit un `SwarmMessage` et retourne `Future[void]`. Elle ne peut pas répondre directement — elle traite le message et peut en publier d'autres.

### 23.2. newEventBus(), subscribe(), publish()

```nim
proc newEventBus*(): EventBus
proc subscribe*(bus: EventBus, topic: string, handler: MessageHandler)
proc publish*(bus: EventBus, topic: string, sender: string, content: string, metadata: JsonNode = newJNull())
```

**newEventBus()** crée un bus vide. **subscribe()** enregistre un handler sur un topic. **publish()** diffuse le message à tous les abonnés du topic.

```
┌───────────────────────────────────────────────────────────────────┐
│                          EventBus                                 │
│                                                                   │
│   subs: Table[string, seq[MessageHandler]]                        │
│                                                                   │
│   "task.research"  ──►  [handler_A, handler_C]                    │
│   "task.writing"  ──►  [handler_B]                                │
│   "result.review" ──►  [handler_A, handler_B, handler_C]         │
│   "human.ask"     ──►  [hitl_handler]                             │
│                                                                   │
│   publish("task.research", "User", "Cherche X") ──►               │
│     handler_A(SwarmMessage(topic:"task.research",...))  ──► async │
│     handler_C(SwarmMessage(topic:"task.research",...))  ──► async│
└───────────────────────────────────────────────────────────────────┘
```

### 23.3. Routage par topic — Le design Pub/Sub

Le Pub/Sub (Publish/Subscribe) est un pattern de **découplage temporel et spatial** :

- **Découplage temporel** : L'envoyeur n'attend pas la réponse. `publish()` est fire-and-forget.
- **Découplage spatial** : L'envoyeur ne sait pas qui reçoit. Les abonnés peuvent changer à tout moment.

**Topics hiérarchiques** — Convention de nommage :

```nim
# Niveaux de topics
"task.research"        # Tâche de recherche
"task.writing"        # Tâche de rédaction
"task.code"           # Tâche de code
"result.research"     # Résultat de recherche
"result.review"       # Résultat de revue
"error.*"             # Toutes les erreurs
"node.heartbeat"      # Battement de cœur des nœuds
"node.discovery"      # Découverte de nouveaux nœuds
"human.ask"           # Question à l'humain
"human.answer"        # Réponse de l'humain
```

**Note** : Actuellement, les topics sont des correspondances exactes. Un abonnement à `"task.*"` ne capte pas `"task.research"`. Les topics wildcard sont une amélioration proposée.

### 23.4. Exemple : Pipeline de traitement séquentiel

```nim
import nimagent
import nimagent/swarm/bus

let bus = newEventBus()

# ─── Agent 1 : Chercheur ───
let chercheur = newAgent(
  name = "Chercheur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(systemPrompt: "Tu es un chercheur. Trouve des informations factuelles.")
)

# ─── Agent 2 : Rédacteur ───
let redacteur = newAgent(
  name = "Rédacteur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(systemPrompt: "Tu es un rédacteur. Transforme les notes en texte structuré.")
)

# ─── Abonnement du chercheur au topic "input" ───
bus.subscribe("input", proc(msg: SwarmMessage): Future[void] {.async.} =
  let resultat = await chercheur.run(msg.content)
  # Publier le résultat sur le topic suivant du pipeline
  bus.publish("research.done", "Chercheur", resultat)
)

# ─── Abonnement du rédacteur au topic "research.done" ───
bus.subscribe("research.done", proc(msg: SwarmMessage): Future[void] {.async.} =
  let resultat = await redacteur.run("Rédige un article basé sur ces notes:\n" & msg.content)
  bus.publish("output", "Rédacteur", resultat)
)

# ─── Abonnement au résultat final ───
bus.subscribe("output", proc(msg: SwarmMessage): Future[void] {.async.} =
  echo "📊 RÉSULTAT FINAL:"
  echo msg.content
)

# ─── Lancement du pipeline ───
bus.publish("input", "Utilisateur", "Quelles sont les causes de la révolution industrielle ?")
```

**Flux de messages :

```
Utilisateur ──[input]──► Chercheur ──[research.done]──► Rédacteur ──[output]──► Console
```

### 23.5. Propriétés du bus — Fire-and-forget et asyncCheck

La fonction `publish()` utilise `asyncCheck` pour lancer les handlers :

```nim
for handler in bus.subs[topic]:
  asyncCheck handler(msg)  # N'attend pas la fin !
```

**Implications :

- `publish()` retourne immédiatement — les handlers s'exécutent en parallèle
- Si un handler lève une exception, `asyncCheck` la capture et la signale
- L'ordre d'exécution des handlers n'est **pas garanti** (concurrence asynchrone)

**Pour un pipeline séquentiel**, vous devez chaîner les topics comme dans l'exemple ci-dessus.

### 23.6. Améliorations proposées

1. **Topics wildcard** : `subscribe("task.*", handler)` capture `"task.research"`, `"task.code"`, etc. Implémentation avec `startsWith` ou pattern matching.

2. **Message persistence** : Option pour retenir les messages publiés quand aucun abonné n'existe, et les délivrer quand un abonné s'enregistre (pour la découverte tardive).

3. **Type-safe topics** : Des topics typés (pas seulement string) pour attraper les erreurs de topic au compile-time :

```nim
type Topic[T] = distinct string
let researchTopic: Topic[string] = Topic[string]("task.research")
subscribe(bus, researchTopic, proc(msg: T): Future[void] {.async.} = ...)
```

4. **Message acknowledgement** : Un mécanisme ACK pour que l'envoyeur sache si le message a été reçu et traité.

5. **Bus distribué** : Un bus qui traverse les frontières processus via TCP/WebSocket, pour des essaims multi-machines.

6. **Priorité de messages** : Permettre des messages prioritaires qui coupent la file d'attente.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — EventBus (`src/swarm/bus.nim`)

```nim
type
  SwarmMessage* = object
    topic*: string
    sender*: string
    content*: string
    metadata*: JsonNode  # Données structurées additionnelles

  MessageHandler* = proc(msg: SwarmMessage): Future[void] {.closure.}

  EventBus* = ref object
    subs: Table[string, seq[MessageHandler]]

proc newEventBus*(): EventBus =
  EventBus(subs: initTable[string, seq[MessageHandler]]())

proc subscribe*(bus: EventBus, topic: string, handler: MessageHandler) =
  if not bus.subs.hasKey(topic):
    bus.subs[topic] = @[]
  bus.subs[topic].add(handler)

proc publish*(bus: EventBus, topic, sender, content: string, metadata: JsonNode = newJNull()) =
  let msg = SwarmMessage(topic: topic, sender: sender, content: content, metadata: metadata)
  if bus.subs.hasKey(topic):
    for handler in bus.subs[topic]:
      asyncCheck handler(msg)
```

**Design : fire-and-forget**  
La méthode `publish` ne bloque pas. Elle appelle `asyncCheck handler(msg)` pour chaque abonné, ce qui lance la tâche en arrière-plan et reprend immédiatement. Si un handler plante (exception), `asyncCheck` capture l'erreur sans la propager — le bus reste stable même si un acteur défaillant reçoit le message.

**Pourquoi pas de `await` dans publish ?**  
Parce que `publish` n'est pas une procédure `async`. Elle est appelée depuis du code synchrone (l'agent exécutant un outil). `asyncCheck` est le moyen de lancer des tâches async depuis du code sync dans Nim.

**Limitation : pas de garantie de livraison**  
Si un handler est lent (ex: requête LLM de 10s), `publish` ne l'attend pas. Le message est "lancé et oublié". Pour une livraison garantie, il faudrait un système de file d'attente persistente (RabbitMQ, Redis Streams).

### Idées d'amélioration (non implémentées)

- **File d'attente persistante** : Remplacer la `seq[MessageHandler]` par un buffer sur disque pour survivre aux redémarrages.
- **Topic hiérarchique** : Support des wildcards (`task.*`, `agent.1.*`) pour s'abonner à des familles de topics.
- **Priorité** : Ajouter un champ `priority` à `SwarmMessage` et trier la file d'attente par priorité avant distribution.



---


*Voir aussi : Chapitre 29 (SwarmActor), Chapitre 30 (HITL), Chapitre 31 (SwarmNode), Chapitre 32 (Patterns).*
