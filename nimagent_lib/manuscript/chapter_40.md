# Chapter 40 – Swarm Patterns — From Theory to Production

## 🎓 Guide du débutant

Un **swarm** d'agents est comme une colonie de fourmis : chaque agent est simple, mais ensemble ils résolvent des problèmes complexes. Ce chapitre transforme les idées du chapitre 27 en **code exécutable**.

### 35.1. Pattern 1 : Pipeline séquentiel (file d'attente)

Le plus simple : les agents passent le résultat au suivant, comme une chaîne d'assemblage.

```nim
import nimagent
import nimagent/swarm/[bus, actor]

proc pipelineExample() {.async.} =
  let bus = newEventBus()
  
  # Agent 1 : Reçoit une requête, extrait les mots-clés
  let extractor = newSwarmActor("extractor", bus)
  extractor.onMessage = proc(msg: SwarmMessage) {.async.}:
    if msg.topic == "user.request":
      let keywords = extractKeywords(msg.payload)
      await bus.publish("keywords.ready", keywords)
  
  # Agent 2 : Fait une recherche avec les mots-clés
  let searcher = newSwarmActor("searcher", bus)
  searcher.onMessage = proc(msg: SwarmMessage) {.async.}:
    if msg.topic == "keywords.ready":
      let results = await searchDatabase(msg.payload)
      await bus.publish("search.results", results)
  
  # Agent 3 : Synthétise une réponse
  let synthesizer = newSwarmActor("synthesizer", bus)
  synthesizer.onMessage = proc(msg: SwarmMessage) {.async.}:
    if msg.topic == "search.results":
      let answer = await agentLLM.synthesize(msg.payload)
      await bus.publish("final.answer", answer)
  
  # Démarrer la chaîne
  await bus.publish("user.request", "Quel est le sens de la vie ?")
```

### 35.2. Pattern 2 : Vote majoritaire (redondance)

3 agents résolvent le même problème indépendamment. On prend la réponse la plus fréquente.

```nim
proc majorityVote(question: string): string {.async.} =
  let agents = @[
    newAgent("A", providerA),
    newAgent("B", providerB),
    newAgent("C", providerC),
  ]
  
  # Lancer en parallèle
  var answers: seq[Future[string]] = @[]
  for agent in agents:
    answers.add(agent.run(question))
  
  let results = await all(answers)
  return mostFrequent(results)  # Vote majoritaire
```

### 35.3. Pattern 3 : Débat dialectique

Agent 1 argumente **POUR**, Agent 2 argumente **CONTRE**, Agent 3 fait la synthèse.

```nim
proc dialecticalDebate(topic: string): string {.async.} =
  let thesis = await agentPro.run("Argumente POUR : " & topic)
  let antithesis = await agentCon.run("Argumente CONTRE : " & topic)
  let synthesis = await agentSynth.run(
    "Synthétise :\nPOUR: " & thesis & "\nCONTRE: " & antithesis
  )
  return synthesis
```

### 35.4. Pattern 4 : Marché d'agents (enchères)

Les agents **enchérissent** pour accomplir une tâche. Celui qui promet le meilleur ratio qualité/coût gagne.

```nim
type
  Bid* = object
    agentId*: string
    estimatedCost*: float    # Tokens estimés
    estimatedQuality*: float # Confiance en %
    bidScore*: float         # Quality / Cost

proc auction(task: string): Bid {.async.} =
  var bids: seq[Bid] = @[]
  for agent in agents:
    let bid = await agent.estimateTask(task)
    bids.add(bid)
  
  return bids.maxByIt(it.bidScore)  # Meilleur rapport Q/C
```

---

## 💻 Référence API

### Swarm en production

| Procédure | Signature | Usage |
|---|---|---|
| `newEventBus` | `(): EventBus` | Bus de messages central |
| `publish` | `(bus, topic, payload): Future[void]` | Envoi asynchrone |
| `subscribe` | `(bus, topic, handler): void` | Écoute de topic |
| `newSwarmActor` | `(name, bus): SwarmActor` | Wrapper agent pour swarm |
| `broadcast` | `(bus, topic, payload): void` | Envoie à tous |

---

## 🔬 Expert Corner — Deep Dive

### Implémentation des topologies dans `src/swarm/node.nim`

Le module `node.nim` ne fixe pas la topologie. Il fournit les briques : `neighbors`, `topologyRole`, `GossipMessage`. C'est au développeur d'instancier une topologie.

#### Exemple : Étoile

```nim
# hub.nim — Le nœud central
let hub = newSwarmNode(agent, bus)
hub.topologyRole = "leader"
hub.capabilities = @[NodeCapability(name: "orchestrate", confidence: 0.95)]

# worker.nim — Les nœuds périphériques
let worker = newSwarmNode(agent, bus)
worker.topologyRole = "worker"
worker.neighbors["hub"] = NeighborInfo(nodeId: "hub")
```

L'étoile se forme quand tous les workers ont "hub" comme seul voisin. Le hub, lui, doit connaître tous les workers (il reçoit leurs `gkDiscovery` et `gkNeighborList`).

#### Exemple : Gossip mesh

```nim
# Chaque nœud connaît 3–5 voisins aléatoires
for i in 0..<5:
  let neighborId = randomPeer(allNodeIds)
  node.neighbors[neighborId] = NeighborInfo(
    nodeId: neighborId,
    lastSeen: epochTime(),
    capabilities: @[]
  )
```

La topologie maille se forme sans configuration centralisée : chaque nœud se connecte à quelques pairs, et le gossip propage l'information.

#### Patterns actuellement supportés par le code

| Pattern | Support | Source |
|---|---|---|
| **Pipeline** (A → B → C) | ✅ Oui | `actor.nim` (chaine d'outbox→inbox) |
| **Étoile** | ⚠️ Partiel | `node.nim` (topologyRole + neighbors) |
| **Maille/Gossip** | ✅ Oui | `node.nim` (gkNeighborList) |
| **Hiérarchique** | ⚠️ Partiel | `topologyRole` = leader/worker/relay |
| **Map-reduce** | ❌ Non | Pas implémenté |
| **CRDT** | ❌ Non | Pas implémenté |
| **Consensus Raft** | ❌ Non | Pas implémenté |

### Idées d'amélioration (non implémentées)

1. **Auto-topologie** : Les nœuds commencent sans voisins et se connectent dynamiquement selon la latence mesurée (protocole « small-world » de Kleinberg).
2. **CRDTs** : Ajouter des types de données répliqués sans conflit (counters, sets, registers) pour que deux agents puissent modifier une variable simultanément sans perte de données.
3. **Consensus Raft/PBFT** : Pour les décisions critiques (ex: mise à jour globale), exiger un vote à 2/3 des nœuds actifs.
4. **Économie de tokens** : Chaque agent a un budget de tokens. Publier sur le bus coûte des tokens — cela empêche le spam et encourage l'efficacité.
5. **Swarm immunologique** : Des agents « sentinelles » qui surveillent le comportement des autres et isolent les agents suspects (anomalie détectée par M1/M4).
6. **Évolution de swarm** : Les agents peuvent se cloner, muter leurs paramètres (V1–V5), et « mourir » si leur fitness (taux de réussite des tâches) tombe sous un seuil.

---

*Ce chapitre fait le pont entre les concepts de swarm (ch. 27–32) et les patterns de production réels. Ce qui est en ⚠️ partiel existe dans le code mais nécessite une configuration manuelle du développeur.*

---

*Voir aussi : Chapitre 31 (SwarmNode), Chapitre 32 (Patterns), Chapitre 42 (Network).*
