## Chapitre 31 — Node : l'unité souveraine de l'essaim

> *Un Node est un citoyen du réseau. Il a une identité, des compétences, des voisins, et le droit de refuser.*

Le module `swarm/node.nim` introduit **SwarmNode** — un nœud autonome dans un essaim distribué. Là où `SwarmActor` est un simple enveloppe-agent (inbox → agent → outbox), le **Node** est une entité riche avec identité, découvrabilité, routage, santé et métadonnées.

## 26.1 — Pourquoi Node quand SwarmActor existe déjà ?

| Aspect | SwarmActor | SwarmNode |
|--------|-----------|-----------|
| Identité | Héritée de l'agent | Propre (nodeId) |
| Capacités | Aucune déclaration | Déclarées avec confiance |
| Voisins | Inconnu | Table de NeighborInfo |
| Routage | Fixe (inbox→outbox) | Dynamique (routeTo par capacité) |
| Santé | Aucun suivi | Heartbeat + isHealthy |
| Découverte | Aucune | Gossip (discovery, retirement) |
| États | Aucun | 6 états (Offline → Ready → Busy → Degraded → Stopped) |
| Topologie | Aucun rôle | leader/worker/relay/observer |

**En résumé** : SwarmActor = exécutant aveugle. SwarmNode = citoyen souverain de l'essaim.

## 26.2 — Types fondamentaux

### NodeState — Les 6 états d'un nœud

```
┌──────────┐    start()    ┌──────────┐    ready    ┌───────┐
│ Offline  │──────────────▶│ Starting │──────────▶│ Ready │
└──────────┘              └──────────┘            └───┬───┘
                                                       │
                              ┌────────────────────────┤
                              │ tâche entrante         │ voisin perdu
                              ▼                        ▼
                          ┌──────┐               ┌──────────┐
                          │ Busy │               │ Degraded │
                          └──┬───┘               └─────┬────┘
                             │ tâche finie              │ récupéré
                             ▼                          ▼
                          ┌───────┐              ┌────────┐    stop()    ┌─────────┐
                          │ Ready │              │ Ready  │─────────────▶│ Stopped │
                          └───────┘              └────────┘              └─────────┘
```

```nim
type NodeState* = enum
  nsOffline    ## Nœud à l'arrêt
  nsStarting   ## Initialisation en cours
  nsReady      ## Prêt à recevoir
  nsBusy       ## En cours de traitement
  nsDegraded   ## Opérationnel mais capacité réduite
  nsStopped    ## Arrêté proprement
```

### NodeCapability — Déclaration de compétence

```nim
type NodeCapability* = object
  name*: string        ## ex: "research", "coding", "review"
  description*: string ## Description humaine
  confidence*: float   ## Auto-évaluation 0.0–1.0
```

Le champ `confidence` est clé : un nœud peut declaring `("coding", "Nim expert", 0.9)` et `("python", "Python basic", 0.3)`. Le routeur utilise cette confiance pour choisir le meilleur nœud.

### NeighborInfo — Perception des voisins

```nim
type NeighborInfo* = object
  nodeId*: string
  lastSeen*: float     ## epochTime du dernier heartbeat
  capabilities*: seq[string]  ## Noms des capacités offertes
  latency*: float      ## Latence estimée en ms
  reliability*: float  ## Score historique 0.0–1.0
```

Chaque nœud maintient sa propre vue du réseau. C'est un modèle **partiellement distribué** : aucun nœud n'a la vue complète, mais les heartbeats et le gossip propagent l'information.

### GossipKind — Les 6 types de messages de gossip

```nim
type GossipKind* = enum
  gkHeartbeat     ## "Je suis vivant"
  gkDiscovery     ## "Me voici"
  gkCapability   ## "Je sais maintenant faire X"
  gkStateChange  ## "Je suis maintenant busy"
  gkRetirement   ## "Au revoir"
  gkNeighborList ## "Voici qui je connais"
```

## 26.3 — SwarmNode : le type principal

```nim
type SwarmNode* = ref object
  nodeId*: string                    ## Identité unique
  agent*: Agent                      ## L'agent sous-jacent
  bus*: EventBus                     ## Bus de communication partagé
  state*: NodeState                  ## État courant
  capabilities*: seq[NodeCapability] ## Compétences déclarées
  inboxTopics*: seq[string]          ## Topics d'écoute
  outboxTopic*: string               ## Topic de publication
  neighbors*: Table[string, NeighborInfo]  ## Table de routage
  metadata*: JsonNode                ## Métadonnées arbitraires
  heartbeatIntervalMs*: int          ## Intervalle heartbeat (défaut: 5000)
  lastHeartbeat*: float              ## Dernier heartbeat envoyé
  messageCount*: int                 ## Total messages traités
  startTime*: float                  ## Moment du démarrage
  topologyRole*: string             ## "leader", "worker", "relay", "observer"
```

Le champ `topologyRole` permet de structurer l'essaim : un nœud leader peut prendre des décisions, un relay peut transmettre des messages, un observer peut collecter des métriques.

## 26.4 — Constructeur : newSwarmNode

```nim
proc newSwarmNode*(
  agent: Agent,
  bus: EventBus,
  capabilities: seq[NodeCapability] = @[],
  inboxTopics: seq[string] = @[],
  outboxTopic: string = "",
  heartbeatIntervalMs: int = 5000,
  topologyRole: string = "worker"
): SwarmNode
```

Le `nodeId` est dérivé du nom de l'agent : `agent.name & "_" & $hash(agent.name)`.

### Exemple : Créer un nœud chercheur

```nim
import nimagent/swarm/node
import nimagent/swarm/bus
import nimagent/agent
import nimagent/providers/ollama

let bus = newEventBus()

let chercheur = newSwarmNode(
  agent = newAgent("Chercheur", newOllamaProvider(model="qwen3:8b")),
  bus = bus,
  capabilities = @[
    NodeCapability(name: "research", description: "Recherche approfondie", confidence: 0.85),
    NodeCapability(name: "summarize", description: "Synthèse de documents", confidence: 0.7)
  ],
  inboxTopics = @["task.research"],
  outboxTopic = "result.research",
  topologyRole = "worker"
)
```

## 26.5 — Gestion des capacités

### addCapability / removeCapability

```nim
proc addCapability*(node: SwarmNode, cap: NodeCapability)
proc removeCapability*(node: SwarmNode, capName: string)
```

`addCapability` announce aussi la nouvelle capacité sur le bus via `node.capability` topic :

```nim
node.bus.publish("node.capability", node.nodeId, cap.name,
  %*{"description": cap.description, "confidence": cap.confidence})
```

### getCapabilities / hasCapability / getCapabilityConfidence

```nim
proc getCapabilities*(node: SwarmNode): seq[string]
proc hasCapability*(node: SwarmNode, capName: string): bool
proc getCapabilityConfidence*(node: SwarmNode, capName: string): float
```

`getCapabilityConfidence` retourne 0.0 si la capacité n'existe pas — utile pour le routage :

```nim
let conf = node.getCapabilityConfidence("coding")
if conf > 0.5:
  echo "Ce nœud peut coder avec confiance ", conf
```

## 26.6 — Gestion des voisins

### addNeighbor / removeNeighbor / getNeighbor

```nim
proc addNeighbor*(node: SwarmNode, info: NeighborInfo)
proc removeNeighbor*(node: SwarmNode, neighborId: string)
proc getNeighbor*(node: SwarmNode, neighborId: string): Option[NeighborInfo]
```

`getNeighbor` retourne un `Option[NeighborInfo]` — type sûr, pas de nil :

```nim
if let neighbor = node.getNeighbor("Coder_x7f3b"); neighbor.isSome:
  echo "Voisin trouvé : ", neighbor.get().nodeId
  echo "Fiabilité : ", neighbor.get().reliability
```

### findNeighborsWithCapability

```nim
proc findNeighborsWithCapability*(node: SwarmNode, capName: string): seq[NeighborInfo]
```

Cherche tous les voisins qui offrent une capacité spécifique. Essentiel pour le routage :

```nim
let codeurs = node.findNeighborsWithCapability("coding")
echo "Codeurs disponibles : ", codeus.len
for c in codeurs:
  echo "  ", c.nodeId, " (fiabilité: ", c.reliability, ")"
```

### getNeighborCount

```nim
proc getNeighborCount*(node: SwarmNode): int
```

Simple compteur. Utile pour les diagnostics.

## 26.7 — Routage

### routeTo — Le cerveau du routage

```nim
proc routeTo*(node: SwarmNode, targetCapability: string): string
```

Algorithme de sélection :
1. Trouve tous les voisins avec la capacité demandée
2. Trie par **fiabilité décroissante**, puis **latence croissante
3. Retourne le nodeId du meilleur candidat ("" si aucun)

```nim
let targetId = node.routeTo("coding")
if targetId != "":
  node.bus.publish("task.coding", node.nodeId, "Code ce module", %*{"target": targetId})
else:
  echo "Aucun codeur disponible dans mon voisinage"
```

### broadcastToNeighbors

```nim
proc broadcastToNeighbors*(node: SwarmNode, topic: string,
                           content: string, metadata: JsonNode = newJNull())
```

Envoie à tous les voisins via le bus. Utile pour les annonces globales :

```nim
node.broadcastToNeighbors("announcement", "Nouvelle version disponible")
```

## 26.8 — Santé et Heartbeat

### heartbeat

```nim
proc heartbeat*(node: SwarmNode)
```

Publie un heartbeat complet sur le bus :

```nim
node.bus.publish("node.heartbeat", node.nodeId, $node.state, %*{
  "capabilities": node.getCapabilities(),
  "messageCount": node.messageCount,
  "uptime": $(epochTime() - node.startTime),
  "topologyRole": node.topologyRole
})
```

### isHealthy

```nim
proc isHealthy*(node: SwarmNode): bool
```

Un nœud est sain si :
- Son état n'est pas `nsOffline` ni `nsStopped`
- Son dernier heartbeat date de moins de 3× `heartbeatIntervalMs`

```nim
if node.isHealthy():
  echo "Nœud en bonne santé"
else:
  echo "⚠ Nœud indisponible ou stale"
```

### checkNeighborHealth

```nim
proc checkNeighborHealth*(node: SwarmNode, staleThresholdMs: int = 15000)
```

Nettoie les voisins stalés (dernier heartbeat > seuil) et publie un événement `node.neighbor_lost` pour chacun :

```nim
node.checkNeighborHealth(staleThresholdMs = 30000)  # 30s de tolérance
```

## 26.9 — Cycle de vie : start / stop

### start()

```nim
proc start*(node: SwarmNode)
```

Le démarrage effectue 4 actions cruciales :

1. **Souscription aux inboxTopics** : Chaque message déclenche `agent.run()`, l'état passe Busy→Ready
2. **Souscription à "node.discovery"** : Détecte les nouveaux nœuds, les ajoute aux voisins
3. **Souscription à "node.heartbeat"** : Met à jour `lastSeen` des voisins existants
4. **Annonce de soi** : Publie sur "node.discovery" avec capacités et rôle topologique

```nim
# Détail de la boucle inbox :
bus.subscribe(topic, proc(msg: SwarmMessage): Future[void] {.async.} =
  node.messageCount += 1
  node.state = nsBusy
  let prompt = "Message de [" & msg.sender & "] sur [" & msg.topic & "]:\n" & msg.content
  let response = await node.agent.run(prompt)
  if node.outboxTopic != "":
    node.bus.publish(node.outboxTopic, node.nodeId, response)
  node.state = nsReady
)
```

### stop()

```nim
proc stop*(node: SwarmNode)
```

Arrêt gracieux : publie un `node.retirement` avec statistiques finales :

```nim
node.bus.publish("node.retirement", node.nodeId, "Node stopping", %*{
  "finalMessageCount": node.messageCount,
  "uptime": $(epochTime() - node.startTime)
})
```

## 26.10 — Statistiques et métadonnées

### getStats

```nim
proc getStats*(node: SwarmNode): JsonNode
```

Retourne un snapshot complet :

```nim
echo node.getStats()
# {
#   "nodeId": "Chercheur_3847291",
#   "state": "nsReady",
#   "capabilities": ["research", "summarize"],
#   "neighborCount": 3,
#   "messageCount": 42,
#   "uptime": "3600.123",
#   "topologyRole": "worker",
#   "healthy": true
# }
```

### setMetadata / getMetadata

```nim
proc setMetadata*(node: SwarmNode, key: string, value: JsonNode)
proc getMetadata*(node: SwarmNode, key: JsonNode): JsonNode
```

Stockage clé-valeur arbitraire pour les extensions :

```nim
node.setMetadata("version", %"2.1.0")
node.setMetadata("priority", %5)
node.setMetadata("tags", %*["urgent", "review"])

let tags = node.getMetadata("tags")
```

## 26.11 — Exemple complet : Essaim de 3 nœuds avec découverte

```nim
import nimagent
import nimagent/swarm/[bus, node]

# ── 1. Bus partagé ──
let bus = newEventBus()

# ── 2. Créer les nœuds ──
let chercheur = newSwarmNode(
  agent = newAgent("Chercheur", newOllamaProvider(model="qwen3:8b")),
  bus = bus,
  capabilities = @[NodeCapability(name: "research", description: "Recherche", confidence: 0.9)],
  inboxTopics = @["task.research"],
  outboxTopic = "result.research",
  topologyRole = "worker"
)

let codeur = newSwarmNode(
  agent = newAgent("Codeur", newOllamaProvider(model="deepseek-coder-v2:16b")),
  bus = bus,
  capabilities = @[NodeCapability(name: "coding", description: "Code Nim", confidence: 0.85)],
  inboxTopics = @["task.coding"],
  outboxTopic = "result.coding",
  topologyRole = "worker"
)

let reviewer = newSwarmNode(
  agent = newAgent("Reviewer", newOllamaProvider(model="qwen3:8b")),
  bus = bus,
  capabilities = @[NodeCapability(name: "review", description: "Revue code", confidence: 0.8)],
  inboxTopics = @["task.review"],
  outboxTopic = "result.review",
  topologyRole = "observer"
)

# ── 3. Démarrage (discovery + heartbeat automatiques) ──
chercheur.start()
codeur.start()
reviewer.start()

# ── 4. Vérifier la découverte mutuelle ──
echo "Chercheur connaît ", chercheur.getNeighborCount(), " voisins"
echo "Codeur connaît ", codeur.getNeighborCount(), " voisins"

# ── 5. Routage dynamique ──
let targetId = chercheur.routeTo("coding")
echo "Pour coder, le Chercheur envoie à : ", targetId

# ── 6. Vérification santé ──
chercheur.heartbeat()
chercheur.checkNeighborHealth()

# ── 7. Stats ──
echo chercheur.getStats()
echo codeur.getStats()
echo reviewer.getStats()
```

```
Résultat attendu :
Chercheur connaît 2 voisins
Codeur connaît 2 voisins
Pour coder, le Chercheur envoie à : Codeur_x7f3b
{"nodeId":"Chercheur_3847291","state":"nsReady","capabilities":["research"],"neighborCount":2,...}
```

## 26.12 — Node vs SwarmActor : quand utiliser quoi ?

| Scénario | Utiliser |
|----------|----------|
| Pipeline séquentiel fixe | SwarmActor |
| Essaim avec découverte dynamique | SwarmNode |
| Besoin de routage par capacité | SwarmNode |
| Topologie mesh/décentralisée | SwarmNode |
| Simple proxy inbox→agent→outbox | SwarmActor |
| Surveillance de santé | SwarmNode |
| Multi-rôles (leader/worker/relay) | SwarmNode |
| Essaim de 2-3 agents simple | SwarmActor |
| Essaim de 10+ agents | SwarmNode |

## Améliorations proposées

1. **Heartbeat automatique** : Actuellement `heartbeat()` doit être appelé manuellement. Ajouter une boucle async qui bat automatiquement :

```nim
proc startHeartbeatLoop*(node: SwarmNode): Future[void] {.async.} =
  while node.state notin {nsOffline, nsStopped}:
    node.heartbeat()
    await sleepAsync(node.heartbeatIntervalMs)
```

2. **Routage multi-sauts** : `routeTo` ne cherche que parmi les voisins directs. Ajouter un routage en profondeur : si aucun voisin direct n'a la capacité, interroger les voisins de voisins (TTL limité) :

```nim
proc routeToDFS*(node: SwarmNode, cap: string, maxHops: int = 3): string =
  # Parcours en largeur dans le réseau de voisins
  ...
```

3. **Metric de fiabilité adaptative** : Actuellement `reliability` est statique (initialisé à 1.0). Calculer automatiquement la fiabilité à partir du ratio heartbeat reçu/attendu et du taux de réponse aux messages :

```nim
proc updateReliability*(node: SwarmNode, neighborId: string) =
  let n = node.neighbors[neighborId]
  let expectedBeats = (epochTime() - n.lastSeen) / (node.heartbeatIntervalMs / 1000.0)
  # Ratio = beats reçus / beats attendus
  ...
```

4. **Priorité des messages** : Ajouter un champ `priority` aux SwarmMessage et traiter en priorité les messages haute priorité dans la boucle inbox.

5. **Persistence des voisins** : Sauvegarder la table des voisins sur disque et la restaurer au redémarrage pour que les nœuds retrouvent leurs pairs après un reboot.

6. **Chiffrement inter-nœuds** : Intégrer le module `harness/encryption.nim` pour chiffrer les communications gossip.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Swarm Node (`src/swarm/node.nim`)

#### Types fondamentaux

```nim
type
  NodeState* = enum
    nsOffline, nsStarting, nsReady, nsBusy, nsDegraded, nsStopped

  NodeCapability* = object
    name*: string
    description*: string
    confidence*: float   ## 0.0–1.0 auto-évaluation

  NeighborInfo* = object
    nodeId*: string
    lastSeen*: float
    capabilities*: seq[string]
    latency*: float
    reliability*: float   ## 0.0–1.0 historique

  SwarmNode* = ref object
    nodeId*: string
    agent*: Agent
    bus*: EventBus
    state*: NodeState
    capabilities*: seq[NodeCapability]
    neighbors*: Table[string, NeighborInfo]
    heartbeatIntervalMs*: int
    lastHeartbeat*: float
    messageCount*: int
    topologyRole*: string   ## "leader", "worker", "relay", "observer"

  GossipKind* = enum
    gkHeartbeat, gkDiscovery, gkCapability, gkStateChange,
    gkRetirement, gkNeighborList
```

**Design : autonomie + discoverability**  
Chaque `SwarmNode` est autonome (décide quoi traiter et quand) et déclare ses capacités via `NodeCapability.confidence`. Si un nœud dit `confidence: 0.9` pour "research", un routeur peut lui confier les requêtes de recherche.

#### Gossip protocol — Heartbeat

```nim
proc startGossip*(node: SwarmNode) {.async.} =
  while node.state != nsStopped:
    let gossip = GossipMessage(
      kind: gkHeartbeat,
      senderId: node.nodeId,
      payload: %*{
        "timestamp": epochTime(),
        "state": $node.state,
        "capabilities": node.capabilities.mapIt(it.name)
      }
    )
    for id, neighbor in node.neighbors:
      await sendGossipTo(neighbor, gossip)
    await sleepAsync(node.heartbeatIntervalMs)
```

**Pourquoi le gossip ?**  
Plutôt que de maintenir une liste centralisée de tous les nœuds, chaque nœud sait seulement de ses voisins. Les informations se propagent par « rumeur » : A connaît B et C, B connaît C et D, donc A découvre D indirectement. C'est scalable à des milliers de nœuds sans hub central.

**Point de vigilance : `neighbors` n'est jamais purgé**  
Si un nœud meurt sans envoyer `gkRetirement`, ses voisins le gardent dans `neighbors` pour toujours. Il faut une purge périodique : `if now - lastSeen > 60s: del(node.neighbors[id])`.

### Idées d'amélioration (non implémentées)

- **Purge automatique des voisins morts** : Supprimer un voisin si `lastSeen > 3 * heartbeatInterval`.
- **Réputation décentralisée** : Chaque nœud maintient un score de réputation pour chaque voisin basé sur la qualité de ses réponses (accuracy, latence).
- **Sharding de tâches** : Un nœud "leader" décompose une tâche complexe en sous-tâches et les distribue aux nœuds "workers" par capacité.
- **Consensus byzantin** : Pour les décisions critiques (ex: mise à jour d'un outil), exiger un vote à 2/3 des nœuds (PBFT).



---

*Voir aussi : Chapitre 29 (SwarmActor), Chapitre 30 (HITL), Chapitre 32 (Patterns).*
