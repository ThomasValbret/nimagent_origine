## Chapitre 32 — Patterns d'essaim : idées stimulantes, ludiques et originales

> *L'essaim n'est pas qu'un pipeline. C'est un écosystème. Voici 12 façons de le penser autrement.*

Ce chapitre explore des patrons d'essaim qui sortent des sentiers battus. Pas que des pipelines chercheur→rédacteur→réviseur. Des idées qui font réfléchir, qui sont amusantes, ou qui ouvrent des directions inattendues.

---

## 27.1 — Le Marché aux Compétences (Capability Market)

**Concept** : Les nœuds sont des marchands sur un marché. Chacun vend ses compétences. Les clients (autres nœuds ou humains) achètent des services avec des tokens fictifs.

```
┌─────────────────────────────────────────────────────┐
│                    MARCHÉ                            │
│                                                     │
│  🏪 Codeur — "coding" à 3 tokens/mot               │
│  🏪 Chercheur — "research" à 2 tokens/page          │
│  🏪 Reviewer — "review" à 1 token/100 lignes        │
│  🏪 Créatif — "brainstorm" à 5 tokens/idée          │
│                                                     │
│  💰 Acheteur = n'importe quel nœud avec budget      │
│  📊 Prix dynamiques : offre/demande                 │
└─────────────────────────────────────────────────────┘
```

```nim
type MarketNode = ref object
  node: SwarmNode
  wallet: int          ## Tokens disponibles
  pricing: Table[string, int]  ## compétence → prix par unité

proc buyService*(buyer: MarketNode, capability: string, budget: int,
                 marketBus: EventBus): Future[string] {.async.} =
  ## Cherche le fournisseur le moins cher pour cette compétence
  let sellers = buyer.node.findNeighborsWithCapability(capability)
  if sellers.len == 0: return "Aucun fournisseur disponible"

  # Trier par prix croissant
  var best: NeighborInfo = sellers[0]
  var bestPrice = int.high
  for s in sellers:
    if buyer.node.hasCapability(s.nodeId): continue  # Ne pas s'acheter à soi-même
    let price = marketPricing[s.nodeId].getOrDefault(capability, 100)
    if price < bestPrice:
      bestPrice = price
      best = s

  if bestPrice > budget:
    return "Budget insuffisant (nécessaire: " & $bestPrice & ", disponible: " & $budget & ")"

  buyer.wallet -= bestPrice
  # Payer le vendeur
  marketBus.publish("market.payment", buyer.node.nodeId,
    $bestPrice, %*{"recipient": best.nodeId, "capability": capability})

  # Envoyer la demande
  marketBus.publish("task." & capability, buyer.node.nodeId,
    "Service demandé (budget: " & $budget & ")", %*{"buyer": buyer.node.nodeId})

  return "Service acheté auprès de " & best.nodeId & " pour " & $bestPrice & " tokens"
```

**Pourquoi c'est intéressant** : Le pricing dynamique reflète la rareté. Si un seul nœud sait coder en Rust, ses prix montent naturellement. L'essaim s'auto-régule économiquement.

---

## 27.2 — La Bibliothèque Vivante (Living Library)

**Concept** : Chaque nœud est un "livre" sur un sujet. Un lecteur (l'humain ou un agent orchestrateur) pose des questions, et les livres "luisent" selon leur pertinence, comme des bougies dans une bibliothèque sombre.

```nim
type LivingBook = ref object
  node: SwarmNode
  title: string          ## ex: "Le Guide du Nim"
  glowLevel: float      ## 0.0-1.0, augmente quand le livre est interrogé
  readCount: int

proc questionToLibrary*(books: seq[LivingBook], question: string,
                        bus: EventBus): Future[string] {.async.} =
  ## Pose une question à toute la bibliothèque. Les livres les plus
  ## pertinents luisent plus fort (activation sémantique).

  var bestBook: LivingBook = nil
  var bestScore = -1.0

  for book in books:
    # Utiliser la similarité cosinus entre la question et le titre/description
    let score = book.node.getCapabilityConfidence("knowledge_" & book.title)
    if score > bestScore:
      bestScore = score
      bestBook = book

  if bestBook != nil:
    bestBook.glowLevel = min(1.0, bestBook.glowLevel + 0.2)  # Le livre "brille"
    bestBook.readCount += 1
    bus.publish("library.glow", bestBook.node.nodeId, bestBook.title,
      %*{"glow": bestBook.glowLevel, "reads": bestBook.readCount})

    return await bestBook.node.agent.run(question)
  return "Aucun livre pertinent trouvé"
```

**Visuel** : Imaginez un dashboard où les livres sont des bougies. Plus un livre est consulté, plus sa flamme est haute. Les livres non consultés s'éteignent progressivement (décroissance temporelle du glow).

---

## 27.3 — L'Essaim Miroir (Mirror Swarm)

**Concept** : Deux essaims identiques travaillent sur le même problème en parallèle. Puis ils se "regardent" et comparent leurs réponses. Les divergences deviennent des sujets de réflexion approfondie.

```
   Essaim A                    Essaim B
  ┌─────────┐               ┌─────────┐
  │ Coder1  │──┐        ┌──│ Coder1' │
  │ Seeker1 │──┤  MIRROR ├──│ Seeker1'│
  │ Review1 │──┘   LENS  └──│ Review1'│
  └─────────┘               └─────────┘
       │                         │
       ▼                         ▼
    Résultat A               Résultat B
       │                         │
       └─────────┬───────────────┘
                 ▼
          ┌─────────────┐
          │  DÉBATEUR   │
          │ Compare A/B  │
          │ Divergences? │
          └─────────────┘
```

```nim
proc mirrorRun*(swarmA, swarmB: seq[SwarmNode], prompt: string,
                bus: EventBus): Future[JsonNode] {.async.} =
  ## Exécute le même prompt dans deux essaims indépendants
  let resultA = await runSwarm(swarmA, prompt, bus)
  let resultB = await runSwarm(swarmB, prompt, bus)

  # Comparer
  let debater = newAgent("Débateur", newOllamaProvider(model="qwen3:8b"))
  let comparison = await debater.run(
    "Compare ces deux réponses. Identifie les divergences importantes :\n\n" &
    "Réponse A: " & resultA & "\n\nRéponse B: " & resultB
  )

  return %*{
    "resultA": resultA,
    "resultB": resultB,
    "divergence": comparison,
    "agreement": resultA == resultB
  }
```

**Application** : Test de robustesse. Si les deux essaims convergent, confiance haute. S'ils divergent, creuser la question.

---

## 27.4 — Le Bazar Persan (Persian Bazaar)

**Concept** : Inspiré du modèle du software "The Cathedral and the Bazaar". Les nœuds ne sont pas ordonnés hiérarchiquement, mais fonctionnent comme des marchands dans un bazar oriental — ils crient leurs offres, négocient, et le meilleur gagne.

```nim
proc bazaarNegotiate*(bus: EventBus, task: string,
                      bazaarNodes: seq[SwarmNode]): Future[string] {.async.} =
  ## 1. Crier la demande sur le bazar
  bus.publish("bazaar.call", "coordinator", task)

  ## 2. Chaque nœud "crie" sa proposition
  var proposals: seq[tuple[nodeId: string, pitch: string, price: float]] = @[]

  for node in bazaarNodes:
    let relevant = node.findNeighborsWithCapability(task)  # Auto-évaluation
    if relevant.len > 0 or node.hasCapability(task):
      let pitch = await node.agent.run(
        "En une phrase, pourquoi es-tu le meilleur pour : " & task &
        " ? (Confiance auto-déclarée : " & $node.getCapabilityConfidence(task) & ")"
      )
      proposals.add((node.nodeId, pitch, node.getCapabilityConfidence(task)))

  ## 3. Le coordinateur choisit (enchère) — meilleur rapport qualité/prix
  proposals.sort(proc(a, b: auto): int = cmp(b.price, a.price))  # Confiance = monnaie

  if proposals.len > 0:
    let winner = proposals[0]
    bus.publish("bazaar.award", "coordinator", winner.nodeId)
    return "Contrat attribué à " & winner.nodeId & " : " & winner.pitch
  return "Aucun volontaire sur le bazar"
```

---

## 27.5 — L'Essaim Évolutif (Evolutionary Swarm)

**Concept** : Mutation + sélection naturelle appliquées aux prompts système des nœuds.

```
Génération 0:  [Prompt A] [Prompt B] [Prompt C] [Prompt D]
                     │         │         │         │
                  Score: 3    Score: 7   Score: 2   Score: 5
                     │         │                   │
                     ✗      ┌───┘               ┌───┘
                            │                   │
Génération 1:        [Prompt B']  [Prompt B'']  [Prompt D']
                    (muté de B)   (crossover B+D) (muté de D)
```

```nim
type EvolvingSwarm = ref object
  population: seq[SwarmNode]
  bus: EventBus
  generation: int
  fitnessFunc: proc(result: string): float

proc evolve*(swarm: EvolvingSwarm, task: string): Future[seq[SwarmNode]] {.async.} =
  ## Exécute la tâche sur toute la population, évalue, sélectionne, mute
  var scores: seq[tuple[node: SwarmNode, score: float]] = @[]

  for node in swarm.population:
    let result = await node.agent.run(task)
    let score = swarm.fitnessFunc(result)
    scores.add((node, score))

  scores.sort(proc(a, b: auto): int = cmp(b.score, a.score))

  # Top 50% survive
  let survivors = scores[0 ..< max(1, scores.len div 2)]

  # Reproduction: copier + muter le systemPrompt
  var newPopulation: seq[SwarmNode] = @[]
  for s in survivors:
    newPopulation.add(s.node)  # Le survivant reste
    # Mutation : le survivant génère un "enfant" muté
    let mutatedPrompt = await s.node.agent.run(
      "Modifie légèrement ce prompt système pour le rendre meilleur. " &
      "Garde le sens mais change la forme :\n" & s.node.agent.config.systemPrompt
    )
    let child = newSwarmNode(
      agent = newAgent(s.node.nodeId & "_child",
                       newOllamaProvider(),
                       config = AgentConfig(systemPrompt: mutatedPrompt)),
      bus = swarm.bus
    )
    newPopulation.add(child)

  swarm.population = newPopulation
  swarm.generation += 1
  return newPopulation
```

**Pourquoi c'est fascinant** : Après N générations, les prompts système des nœuds convergent vers des formulations optimales pour la tâche — sans qu'aucun humain n'ait jamais écrit le prompt final.

---

## 27.6 — Le Jeu de Rôles Distribué (Distributed Roleplay)

**Concept** : Les nœuds jouent des personnages avec des personnalités et des objectifs contradictoires. Le résultat émerge du dialogue, pas de la coordination.

```nim
type RoleplayNode = ref object
  node: SwarmNode
  character: string     ## "Le Conservative", "L'Innovateur", "Le Pragmatic"
  secretGoal: string    ## Objectif caché que les autres ne connaissent pas

proc roleplayScene*(actors: seq[RoleplayNode], scenario: string,
                    bus: EventBus): Future[string] {.async.} =
  ## Chaque acteur reçoit le scénario + sa fiche de personnage
  ## et improvise dans son rôle
  var transcript = ""

  for round in 0 ..< 5:  # 5 tours de table
    for actor in actors:
      let prompt = actor.character &
        "\nScénario: " & scenario &
        "\nTon but secret: " & actor.secretGoal &
        "\nTranscription jusqu'ici:\n" & transcript &
        "\nÀ toi de parler :"

      let line = await actor.node.agent.run(prompt)
      transcript &= "\n[" & actor.node.nodeId & "]: " & line

  return transcript
```

**Exemple** : Débat sur l'architecture d'un système :
- "L'Architecte" veut une solution élégante et théorique
- "Le DevOps" veut quelque chose de déployable demain
- "La Sécurité" veut tout verrouiller
- "Le Product Owner" veut le maximum de features

Le résultat est souvent plus riche qu'un simple brainstorm, car les conflits forcent la créativité.

---

## 27.7 — L'Essaim Immunitaire (Immune Swarm)

**Concept** : Inspiré du système immunitaire. Les nœuds "anticorps" patrouillent et détectent les anomalies. Quand un nœud "pathogène" (qui produit des résultats incorrects) est détecté, il est neutralisé.

```nim
type ImmuneCell = ref object
  node: SwarmNode
  cellType: string  ## "T-Killer", "T-Helper", "B-Cell", "Macrophage"

proc immunePatrol*(cells: seq[ImmuneCell], bus: EventBus) =
  ## Les macrophages inspectent les messages transitant sur le bus.
  ## Les T-Cells vérifient les réponses des agents.
  ## Les B-Cells produisent des "anticorps" (filtres) après exposition.

  bus.subscribe("result.*", proc(msg: SwarmMessage): Future[void] {.async.} =
    # Vérifier si le résultat est "sain"
    for cell in cells:
      if cell.cellType == "T-Killer":
        let verdict = await cell.node.agent.run(
          "Ce résultat contient-il des erreurs évidentes ? Réponds OUI/NON :\n" & msg.content
        )
        if "OUI" in verdict:
          bus.publish("immune.kill", cell.node.nodeId, msg.sender,
            %*{"reason": "Résultat suspect", "originalContent": msg.content})
```

**Usage** : Auto-réparation. Si un modèle délire (hallucination), l'essaim immunitaire le neutralise et redemande une réponse.

---

## 27.8 — La Cartographie Cognitive (Cognitive Cartography)

**Concept** : Les nœuds explorent un espace de problèmes et "dessinent" une carte. Chaque réponse est un point sur la carte. Les zones inexplorées attirent l'attention.

```nim
type CognitiveMap = ref object
  explored: Table[string, float]   ## sujet → score de compréhension (0.0-1.0)
  frontiers: seq[string]           ## Zones frontières non explorées

proc exploreFrontier*(mapper: CognitiveMap, node: SwarmNode): Future[string] {.async.} =
  ## Choisit la frontière la plus intéressante et l'explore
  if mapper.frontiers.len == 0: return "Carte complète !"

  let frontier = mapper.frontiers.shuffle()[0]
  let result = await node.agent.run(
    "Explore ce sujet en profondeur : " & frontier
  )
  mapper.explored[frontier] = 0.7  # Première exploration
  mapper.frontiers.keepItIf(it != frontier)

  # L'exploration peut révéler de nouvelles frontières
  let newFrontiers = await node.agent.run(
    "Quels sous-sujets mériteraient d'être explorés après : " & frontier & " ?"
  )
  # Ajouter les nouvelles frontières
  for f in newFrontiers.split("\n"):
    let trimmed = f.strip()
    if trimmed.len > 0 and trimmed notin mapper.explored:
      mapper.frontiers.add(trimmed)

  return result
```

**Visualisation** : Une carte de la connaissance avec des continents (sujets explorés), des îles (sujets peu explorés), et des mers (sujets inconnus). Les nœuds sont des navires d'exploration.

---

## 27.9 — L'Essaim Jazz (Jazz Improvisation)

**Concept** : Inspiré du jazz — un nœud "mène" (pose le thème), les autres "improvisent" dessus. Pas de partition, juste des règles d'harmonie.

```nim
proc jazzSession*(leader: SwarmNode, sidemen: seq[SwarmNode],
                  theme: string, bus: EventBus): Future[string] {.async.} =
  ## Le leader pose le thème
  let head = await leader.agent.run("Pose un thème créatif sur : " & theme)

  var solos: seq[string] = @[head]

  ## Chaque sideman improvise en réaction
  for sideman in sidemen:
    let context = "Thème : " & head & "\n\nSolo précédent : " & solos[^1]
    let solo = await sideman.agent.run(
      "Improvise sur ce thème. Sois créatif et surprenant, mais reste cohérent :\n" & context
    )
    solos.add(solo)

  ## Le leader reprend pour conclure
  let finale = await leader.agent.run(
    "Conclusion créative reprenant le thème et les solos :\n" &
    solos.join("\n---\n")
  )

  return finale
```

**Usage créatif** : Génération de scénarios, d'idées marketing, de designs — tout ce qui bénéficie de la créativité émergente.

---

## 27.10 — L'Essaim Ant Colony (Optimisation par Phéromones)

**Concept** : Les nœuds déposent des "phéromones" sur les solutions réussies. Les autres nœuds suivent les phéromones. Les phéromones s'évaporent avec le temps.

```nim
type PheromoneTrail = ref object
  quality: float       ## Force de la phéromone (qualité de la solution)
  timestamp: float     ## Quand elle a été déposée
  evaporateRate: float ## Taux d'évaporation par seconde

proc depositPheromone*(trail: var Table[string, PheromoneTrail],
                       solution: string, quality: float) =
  trail[solution] = PheromoneTrail(
    quality: quality,
    timestamp: epochTime(),
    evaporateRate: 0.01  # 1% par seconde
  )

proc evaporate*(trail: var Table[string, PheromoneTrail]) =
  let now = epochTime()
  var toRemove: seq[string] = @[]
  for path, phero in trail:
    let age = now - phero.timestamp
    let remaining = phero.quality * (1.0 - phero.evaporateRate * age)
    if remaining <= 0.01:
      toRemove.add(path)
    else:
      trail[path].quality = remaining
  for r in toRemove:
    trail.del(r)

proc followPheromone*(trail: Table[string, PheromoneTrail]): string =
  ## Retourne le chemin avec la phéromone la plus forte
  var best = ""
  var bestQuality = 0.0
  for path, phero in trail:
    if phero.quality > bestQuality:
      bestQuality = phero.quality
      best = path
  return best
```

**Application** : Optimisation de prompts, de stratégies de recherche, de chemins de résolution. Les solutions qui marchent attirent naturellement plus de nœuds.

---

## 27.11 — L'Essaim Neural (Réseau de Neurones Distribué)

**Concept** : Chaque nœud est un "neurone" avec des poids synaptiques. Le bus est le milieu de propagation. L'apprentissage modifie les poids de connexion.

```nim
type NeuralSynapse = ref object
  source: string
  target: string
  weight: float  ## 0.0-1.0 : force de connexion
  bias: float    ## Seuil d'activation

type NeuralSwarm = ref object
  neurons: seq[SwarmNode]
  synapses: seq[NeuralSynapse]
  bus: EventBus

proc activate*(swarm: NeuralSwarm, input: string): Future[string] {.async.} =
  ## Propagation avant (forward pass) dans le réseau de neurones-essaim
  ## Seuls les neurones dont l'input dépasse le biais de leurs synapses s'activent

  var activeNeurons: seq[string] = @[]

  # Couche d'entrée : les premiers nœuds reçoivent l'input
  for i, neuron in swarm.neurons:
    if i < 3:  # 3 neurones d'entrée
      let activation = await neuron.agent.run("Évalue la pertinence de : " & input)
      activeNeurons.add(neuron.nodeId)

  # Propagation à travers les synapses
  for synapse in swarm.synapses:
    if synapse.source in activeNeurons:
      let target = swarm.neurons.filterIt(it.nodeId == synapse.target)
      if target.len > 0:
        let result = await target[0].agent.run(
          "Poursuis ce raisonnement (poids: " & $synapse.weight & ") :\n" & input
        )
        activeNeurons.add(synapse.target)

  # Couche de sortie
  let outputNeuron = swarm.neurons[^1]
  return await outputNeuron.agent.run("Synthèse finale de : " & input)
```

**Pourquoi c'est stimulant** : L'essaim se comporte comme un réseau de neurones — mais chaque "neurone" est un LLM complet. C'est un méta-réseau : un réseau de réseaux.

---

## 27.12 — Le Concours de Beauté Keynesien (Keynesian Beauty Contest)

**Concept** : Chaque nœud doit deviner ce que les autres nœuds vont répondre, pas ce qui est objectivement correct. (Inspiré du concours de beauté de Keynes et des marchés financiers.)

```nim
proc keynesianContest*(nodes: seq[SwarmNode], question: string,
                       rounds: int = 3, bus: EventBus): Future[JsonNode] {.async.} =
  ## Round 1: Chaque nœud répond objectivement
  ## Round 2: Chaque nœud prédit la réponse moyenne des autres
  ## Round 3: Chaque nœud prédit la prédiction de la prédiction
  var answers: seq[Table[string, string]] = @[]

  for round in 0 ..< rounds:
    var roundAnswers = initTable[string, string]()
    for node in nodes:
      let prompt = if round == 0:
        question
      else:
        "Au tour précédent, les autres agents ont répondu :\n" &
        answers[^1].pairs.toSeq().mapIt(it[1]).join("\n") &
        "\n\nQuelle réponse moyenne penses-tu que les autres vont donner ?"

      let answer = await node.agent.run(prompt)
      roundAnswers[node.nodeId] = answer
    answers.add(roundAnswers)

  # Calculer la convergence
  return %*{
    "rounds": answers.mapIt(it.pairs.toSeq().mapIt(it[1])),
    "convergence": answers[^1].values.toSeq()
  }
```

**Pourquoi c'est intellectuellement riche** : Ça modélise exactement les marchés financiers, les enchères, et les jeux stratégiques. Les agents doivent "penser à ce que les autres pensent que les autres pensent" — récursion infinie tronquée à N tours.

---

## Synthèse des 12 patterns

| Pattern | Type | Originalité | Complexité | Usage réel |
|---------|------|-------------|-----------|-----------|
| Marché aux Compétences | Économique | ★★★★★ | Moyen | Allocation dynamique de ressources |
| Bibliothèque Vivante | Artistique | ★★★★☆ | Simple | Veille documentaire, RAG créatif |
| Essaim Miroir | Vérification | ★★★★★ | Moyen | Robustesse, divergence detection |
| Bazar Persan | Négociation | ★★★★☆ | Moyen | Orchestration décentralisée |
| Essaim Évolutif | Biologique | ★★★★★ | Complexe | Optimisation de prompts, meta-learning |
| Jeu de Rôles | Créatif | ★★★★☆ | Simple | Débat, brainstorm, design |
| Essaim Immunitaire | Sécurité | ★★★★★ | Complexe | Auto-réparation, hallucination detection |
| Cartographie Cognitive | Exploration | ★★★★☆ | Moyen | Veille, audit de connaissances |
| Essaim Jazz | Artistique | ★★★★★ | Simple | Créativité émergente |
| Ant Colony | Optimisation | ★★★★☆ | Complexe | Routing, optimisation de stratégie |
| Essaim Neural | Connectionniste | ★★★★★ | Très complexe | Meta-apprentissage |
| Concours Keynesien | Stratégique | ★★★★★ | Moyen | Modélisation de marchés, théorie des jeux |

**Le fil rouge** : Chaque pattern traite l'essaim non pas comme un pipeline mécanique, mais comme un **écosystème** où l'émergence, la compétition, la coopération et l'adaptation produisent des résultats qu'aucun nœud seul ne pourrait atteindre.

---
---

# Partie VII — Avancé

Modules transversaux : compétences, traçage, sécurité.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Patterns du swarm (`src/swarm/node.nim`)

#### Topologies déclarées par rôle

```nim
type
  SwarmNode* = ref object
    nodeId*: string
    topologyRole*: string   ## "leader", "worker", "relay", "observer"
    neighbors*: Table[string, NeighborInfo]
    capabilities*: seq[NodeCapability]
```

Le champ `topologyRole` est une **déclaration** : le nœud annonce son rôle mais il n'y a pas d'imposition centrale. Un nœud peut être "leader" pour un sous-ensemble de tâches et "worker" pour d'autres. C'est de l'auto-organisation.

#### Cœur du gossip protocol

```nim
type
  GossipKind* = enum
    gkHeartbeat     ## "Je suis vivant"
    gkDiscovery     ## "Je suis nouveau"
    gkCapability    ## "J'ai une nouvelle capacité"
    gkStateChange   ## "Je change d'état"
    gkRetirement    ## "Je quitte le swarm"
    gkNeighborList  ## "Voici qui je connais"

  GossipMessage* = object
    kind*: GossipKind
    senderId*: string
    payload*: JsonNode
```

**Pourquoi 6 types de gossip ?**  
Plutôt qu'un seul message générique, typiser les messages permet de filtrer et traiter chaque type différemment. Le `gkNeighborList` est particulièrement puissant : chaque nœud partage sa table de voisins, permettant à un nouveau nœud de découvrir rapidement le réseau sans contacter un annuaire central.

#### Détection de panne

```nim
type
  NeighborInfo* = object
    nodeId*: string
    lastSeen*: float
    latency*: float          ## Estimation en ms
    reliability*: float     ## 0.0–1.0 historique
```

Un nœud est considéré comme **mort** si `epochTime() - lastSeen > 3 * heartbeatInterval`. Le champ `reliability` est un score historique : chaque succès augmente de 0.01, chaque échec diminue de 0.05 (avec un floor à 0).

#### Patterns non codés en dur

Le code source de nimagent ne **fixe pas** la topologie (anneau, étoile, maille). Il fournit simplement :
1. Les rôles (`topologyRole`)
2. La table des voisins (`neighbors`)
3. La propagation par gossip (`gkNeighborList`)

C'est au **développeur** d'instancier une topologie spécifique en configurant `neighbors` lors du join.

### Idées d'amélioration (non implémentées)

- **Émergence de topologie** : Les nœuds commencent sans voisins et se connectent dynamiquement selon la latence mesurée (protocole « small-world » de Kleinberg).
- **Gossip anti-entropy** : Périodiquement, deux nœuds échangent leurs tables et fusionnent les divergences — comme les anti-entropy repairs de Cassandra.
- **Quorum-based decisions** : Pour les mises à jour globales (ex: ajout d'un outil), exiger un quorum de 2/3 des nœuds actifs.



---

*Voir aussi : Chapitre 31 (SwarmNode), Chapitre 40 (Production), Chapitre 50 (Consensus).*
