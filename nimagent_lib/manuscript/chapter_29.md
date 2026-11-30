## Chapitre 29 — SwarmActor — L'agent comme acteur

### 24.1. SwarmActor, newSwarmActor()

Le SwarmActor est un **adaptateur** qui transforme un `Agent` classique en un acteur du swarm. L'agent ReAct ordinaire vit isolé — le SwarmActor le connecte au bus.

```nim
type SwarmActor* = ref object
  agent*: Agent           # L'agent encapsulé
  bus*: EventBus          # Le bus partagé
  inboxTopics*: seq[string]   # Topics que cet acteur écoute
  outboxTopic*: string        # Topic où il publie ses résultats
```

**Constructeur :

```nim
proc newSwarmActor*(agent: Agent, bus: EventBus, inboxTopics: seq[string], outboxTopic: string = ""): SwarmActor
```

- `inboxTopics` : Liste des topics que l'acteur écoute. Quand un message arrive sur l'un de ces topics, l'agent se lance.
- `outboxTopic` : Le topic où publier le résultat. Vide = pas de publication.

### 24.2. start() — La boucle de réaction asynchrone

```nim
proc start*(actor: SwarmActor)
```

Le `start()` est le cœur battant du SwarmActor. Il fait deux choses :

1. **Abonnement** : S'inscrit à chaque topic dans `inboxTopics`
2. **Réaction** : Pour chaque message reçu, lance le cycle ReAct de l'agent

```
┌─────────────────────────────────────────────────────────────┐
│                     SwarmActor.start()                       │
│                                                             │
│  for topic in inboxTopics:                                  │
│    bus.subscribe(topic, handler)                             │
│         │                                                    │
│         ▼                                                    │
│  handler(msg: SwarmMessage) =                                │
│    1. Formate le message en prompt:                          │
│       "Nouvelle tâche de [sender] sur [topic]: content"     │
│    2. agent.run(prompt) ──► response                        │
│    3. Si outboxTopic != "":                                  │
│       bus.publish(outboxTopic, agent.name, response)       │
└─────────────────────────────────────────────────────────────┘
```

**Le cycle complet d'un message :

```
Bus.publish("task.analysis", "User", "Analyse ce texte")
  │
  ├── Actor1 (inbox: ["task.analysis"]) reçoit le message
  │     └── agent.run("Nouvelle tâche de [User] sur [task.analysis]: Analyse ce texte")
  │           └── Response: "L'analyse révèle..."
  │           └── Bus.publish("result.analysis", "Agent1", "L'analyse révèle...")
  │
  └── Actor2 (inbox: ["task.analysis"]) reçoit aussi le message
        └── Traite en parallèle avec sa propre logique
```

### 24.3. Le pattern inbox/outbox — Architecture par canaux

Le pattern inbox/outbox est inspiré des **CSP** (Communicating Sequential Processes) et des **Actors** de la théorie des systèmes distribués.

**Principe** : Chaque acteur a des canaux d'entrée (inbox) et un canal de sortie (outbox). Les canaux forment un **graphe de traitement**.

```
┌──────────────────────────────────────────────────────┐
│            Pipeline en chaine (topologie linéaire)   │
│                                                      │
│  [User] ──► inbox:research ──► [Chercheur]          │
│              outbox: result.research                   │
│                    │                                  │
│                    ▼                                  │
│              inbox:writing ──► [Rédacteur]           │
│              outbox: result.writing                   │
│                    │                                  │
│                    ▼                                  │
│              inbox:review ──► [Réviseur]             │
│              outbox: output                            │
│                    │                                  │
│                    ▼                                  │
│              [Utilisateur]                           │
└──────────────────────────────────────────────────────┘
```

### 24.4. Exemple : Chaîne de traitement à 3 agents

```nim
import nimagent
import nimagent/swarm/[bus, actor]

let bus = newEventBus()

# ─── Création des 3 agents ───
let chercheur = newAgent(
  name = "Chercheur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(
    maxSteps: 15,
    systemPrompt: "Tu es un chercheur méticuleux. Trouve des faits précis et cites tes sources."
  )
)

let redacteur = newAgent(
  name = "Rédacteur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(
    maxSteps: 10,
    systemPrompt: "Tu es un rédacteur expert. Transforme les notes en article bien structuré."
  )
)

let reviseur = newAgent(
  name = "Réviseur",
  provider = newOllamaProvider(model = "llama3.2"),
  config = AgentConfig(
    maxSteps: 10,
    systemPrompt: "Tu es un réviseur exigeant. Améliore le style, corrige les erreurs, clarifie le propos."
  )
)

# ─── Création des acteurs ───
let actor1 = newSwarmActor(chercheur, bus, @["input"], "research.done")
let actor2 = newSwarmActor(redacteur, bus, @["research.done"], "writing.done")
let actor3 = newSwarmActor(reviseur, bus, @["writing.done"], "output")

# ─── Démarrage des acteurs ───
actor1.start()
actor2.start()
actor3.start()

# ─── Capture du résultat final ───
bus.subscribe("output", proc(msg: SwarmMessage): Future[void] {.async.} =
  echo "\n📝 RÉSULTAT FINAL (de " & msg.sender & "):"
  echo msg.content
)

# ─── Lancement ───
bus.publish("input", "Utilisateur", "Comment l'imprimerie a-t-elle transformé la société européenne ?")
```

**Trace temporelle :

```
T0: bus.publish("input", ...)
T1: Chercheur reçoit, commence ReAct (15 steps max)
T2: Chercheur publie sur "research.done"
T3: Rédacteur reçoit, écrit l'article
T4: Rédacteur publie sur "writing.done"
T5: Réviseur reçoit, révise et améliore
T6: Réviseur publie sur "output"
T7: Handler de sortie affiche le résultat
```

### 24.5. Topologies avancées avec SwarmActor

**Étoile (1 chef, N travailleurs) :

```nim
let bus = newEventBus()

# Le chef distribue les tâches
let chef = newAgent("Chef", provider, config = AgentConfig(systemPrompt: "Distribue les sous-tâches..."))
let chefActor = newSwarmActor(chef, bus, @["input"], "task.assign")

# N travailleurs écoutent "task.assign"
for i in 1..5:
  let worker = newAgent("Worker" & $i, provider)
  let workerActor = newSwarmActor(worker, bus, @["task.assign"], "task.result")
  workerActor.start()

# Le chef écoute les résultats
chefActor.start()
# ...mais il faut aussi abonner le chef aux résultats
bus.subscribe("task.result", proc(msg: SwarmMessage): Future[void] {.async.} =
  let response = await chef.run("Un travailleur a rendu: " & msg.content & "\nSynthétise.")
  bus.publish("output", "Chef", response)
)
```

**Fan-out + Fan-in (parallèle puis agrégation) :

```nim
# L'utilisateur pose une question
bus.subscribe("input", proc(msg: SwarmMessage): Future[void] {.async.} =
  # Fan-out: publier sur plusieurs topics spécialisés
  bus.publish("task.math", "Router", msg.content)
  bus.publish("task.history", "Router", msg.content)
  bus.publish("task.creative", "Router", msg.content)
)

# 3 spécialistes travaillent en parallèle
# (chacun abonné à son topic)

# Fan-in: un agrégateur collecte les résultats
var results: seq[string] = @[]
bus.subscribe("specialist.result", proc(msg: SwarmMessage): Future[void] {.async.} =
  results.add(msg.content)
  if results.len >= 3:
    let combined = results.join("\n\n---\n\n")
    let finalResponse = await aggregator.run("Combine ces 3 perspectives:\n" & combined)
    bus.publish("output", "Aggregator", finalResponse)
)
```

### 24.6. Améliorations proposées

1. **Feedback loop** : Permettre à un acteur de publier sur un topic qui revient vers lui (avec limite de tours pour éviter les boucles infinies).

2. **Actor pool** : Un groupe d'acteurs identiques qui se partagent les messages d'un topic round-robin pour le load balancing.

3. **Actor lifecycle** : Gérer les transitions `created → starting → running → paused → stopped` avec des événements de lifecycle.

4. **Message transformation** : Des handlers de transformation qui modifient les messages avant qu'ils n'atteignent les acteurs (filtres, enrichissement, traduction).

5. **Backpressure** : Quand un acteur est `nsBusy`, mettre en file d'attente les messages entrants au lieu de les perdre.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — SwarmActor (`src/swarm/actor.nim`)

```nim
type
  SwarmActor* = ref object
    agent*: Agent
    bus*: EventBus
    inboxTopics*: seq[string]
    outboxTopic*: string

proc newSwarmActor*(agent: Agent, bus: EventBus, inboxTopics: seq[string], outboxTopic: string = ""): SwarmActor =
  result = SwarmActor(
    agent: agent,
    bus: bus,
    inboxTopics: inboxTopics,
    outboxTopic: outboxTopic
  )

proc start*(actor: SwarmActor) =
  for topic in actor.inboxTopics:
    actor.bus.subscribe(topic, proc(msg: SwarmMessage): Future[void] {.async.} =
      let prompt = "Nouvelle tâche de [" & msg.sender & "] sur le sujet [" & msg.topic & "]:\n" & msg.content
      let response = await actor.agent.run(prompt)
      if actor.outboxTopic != "":
        actor.bus.publish(actor.outboxTopic, actor.agent.name, response)
    )
```

**Architecture : pattern Actor + ReAct**  
Chaque `SwarmActor` est un **wrapper** autour d'un `Agent` classique. Il s'abonne à des `inboxTopics` sur le bus. Quand un message arrive, il :
1. Formate le message en un prompt structuré
2. Appelle `actor.agent.run(prompt)` — le cycle ReAct complet
3. Si configuré, publie la réponse sur `outboxTopic`

**Pourquoi `start()` retourne `void` et pas `Future[void]` ?**  
Parce que `bus.subscribe` enregistre une closure. Le cycle ReAct est déclenché **lazily** quand un message arrive sur le bus, pas au moment de `start()`. L'appel à `start()` est donc synchrone — il enregistre juste l'écouteur.

**Point de vigilance : le handler est une closure**  
La closure capture `actor` (qui est un `ref`). Cela signifie que l'acteur reste en mémoire tant que le bus existe, même si vous n'avez plus de référence explicite à `actor` dans votre code. C'est correct pour un swarm longue durée, mais peut causer une fuite de mémoire si vous créez des milliers d'acteurs temporaires sans désinscrire leurs handlers.

### Idées d'amélioration (non implémentées)

- **Supervision** : Si `actor.agent.run()` crashe, un superviseur redémarre l'acteur automatiquement (pattern Erlang/OTP).
- **Souscription dynamique** : `actor.subscribe("new/topic")` à chaud, sans recréer l'acteur.
- **Load balancing** : Un pool d'acteurs partageant la même inbox, avec un round-robin pour répartir les messages.



---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 30 (HITL), Chapitre 31 (SwarmNode).*
