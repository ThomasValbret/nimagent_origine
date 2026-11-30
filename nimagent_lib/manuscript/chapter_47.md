# Chapter 47 – État du Monde M17 : Graphe de connaissances + RNN hybride

## 🎓 Guide du débutant

**M17** combine deux idées :
1. **Graphe de connaissances** : Stocker les faits du monde comme des entités reliées
2. **RNN/LSTM** : Prédire l'évolution temporelle des observations

### 47.1. Le graphe de connaissances

```
┌─────────────┐  "located_in"   ┌─────────────┐
│   Alice     │ ───────────────→│   Bureau    │
│  (Agent)    │   weight: 0.9   │ (Location)  │
└─────────────┘                 └─────────────┘
       │
       │ "holds"
       ▼
┌─────────────┐
│   Clé USB   │
│  (Object)   │
└─────────────┘
```

Chaque entité a :
- Un `id` unique
- Un type (`Agent`, `Object`, `Location`, `Event`, `Concept`, `Relation`)
- Des propriétés JSON
- Une certitude (`confidence : 0.0–1.0`)

### 47.2. Pourquoi un RNN ?

Un **RNN** (Recurrent Neural Network) mémorise le passé. Contrairement à un réseau feedforward qui traite chaque entrée indépendamment, un RNN a un **état caché** qui évolue :

```
Observation_t → [RNN] → Prédiction_t+1
                     ↑
                État caché_t
                     ↓
              Mémoire du passé
```

Un **LSTM** (Long Short-Term Memory) est un RNN amélioré qui évite l'oubli catastrophique (vanishing gradient).

### 47.3. Exemple rapide

```nim
import nimagent/harness/m17_world_state

let world = initM17WorldState(input_dim = 64, hidden_dim = 128)

# Encoder une observation
world.addEntity(initWorldEntity("bureau", etLocation, confidence = 0.95))
world.addEntity(initWorldEntity("alice", etAgent, confidence = 0.9))
world.addRelation(initWorldRelation("alice", "bureau", "located_in", weight = 0.9))

# Mettre à jour l'état hybride
world.updateHybrid(observation)

# Prédire l'état futur
let future = world.predictFuture(timeSteps = 3)
```

---

## 🔧 Guide du développeur

### Requête dans le graphe

```nim
let agents = world.queryEntities(QueryPattern(
  etype: optSome(etAgent),
  confidenceMin: 0.5
))
```

Retourne toutes les entités de type `etAgent` avec une confiance ≥ 0.5.

### Lire le contexte pour le LLM

```nim
let context = world.getWorldContextForLLM()
```

Génère une chaîne texte qui résume l'état du monde pour injection dans le prompt du LLM.

### Choisir RNN vs LSTM

| Caractéristique | RNN simple | LSTM |
|---|---|---|
| Mémoire | Courte (3–5 pas) | Longue (50–100 pas) |
| Complexité | Faible | Élevée |
| Coût | Bas | Élevé |
| Usage | Prédictions rapides | Mémoire long terme |

```nim
# RNN rapide
let rnn = initRNNCell(input_dim=64, hidden_dim=128)

# LSTM pour mémoire long terme
let lstm = initLSTMCell(input_dim=64, hidden_dim=128)
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m17_world_state.nim`)

#### Types principaux (lignes 12–137)

```nim
type
  EntityType* = enum
    etObject, etAgent, etLocation, etConcept, etEvent, etRelation

  WorldEntity* = object
    id*: string
    etype*: EntityType
    properties*: Table[string, JsonNode]
    created_at*: float
    last_updated*: float
    confidence*: float

  WorldRelation* = object
    source*: string
    target*: string
    reltype*: string
    weight*: float
    properties*: Table[string, JsonNode]

  WorldGraph* = object
    entities*: Table[string, WorldEntity]
    relations*: seq[WorldRelation]
    entityIndex*: Table[EntityType, seq[string]]

  RNNCell* = object
    W_hh*: seq[seq[float]]  # Poids récurrents hidden→hidden
    W_xh*: seq[seq[float]]  # Poids entrée→hidden
    b_h*: seq[float]        # Biais hidden
    hidden_dim*: int
    input_dim*: int
```

**Architecture hybride** : `M17WorldState` contient à la fois un `WorldGraph` (structure explicite) et un `RNNState` + `LSTMState` (dynamics implicites).

#### Forward RNN (`stepRNN`, ligne 231)

```nim
proc stepRNN*(state: var RNNState, input: seq[float]) =
  var newHidden = newSeq[float](state.hidden.len)
  for i in 0..<state.hidden.len:
    var sum = state.cell.b_h[i]
    # Contribution de l'entrée
    for j in 0..<input.len:
      sum += input[j] * state.cell.W_xh[i][j]
    # Contribution de l'état caché précédent
    for j in 0..<state.hidden.len:
      sum += state.hidden[j] * state.cell.W_hh[i][j]
    newHidden[i] = tanh(sum)
  state.hidden = newHidden
  state.step += 1
```

**La fonction `tanh`** écrase les valeurs entre -1 et 1. Sans cette non-linéarité, le RNN serait équivalent à une simple multiplication matricielle (et donc peu expressif).

#### Forward LSTM (`stepLSTM`, ligne 253)

```nim
proc stepLSTM*(state: var LSTMState, cell: LSTMCell, input: seq[float]) =
  let h_prev = state.hidden
  let c_prev = state.cell_state

  # Forget gate : quelle mémoire garder ?
  var f_gate = newSeq[float](cell.hidden_dim)
  for i in 0..<cell.hidden_dim:
    var sum = cell.b_f[i]
    for j in 0..<input.len: sum += input[j] * cell.W_xf[i][j]
    for j in 0..<h_prev.len: sum += h_prev[j] * cell.W_hf[i][j]
    f_gate[i] = sigmoid(sum)

  # Input gate : quelle nouvelle info stocker ?
  var i_gate = newSeq[float](cell.hidden_dim)
  ...
```

**3 portes du LSTM** : Forget (f), Input (i), Output (o). C'est la porte `f_gate` qui empêche l'oubli catastrophique : si `f_gate ≈ 1`, la mémoire cellulaire `c_prev` traverse intacte.

#### Requête par pattern (`queryEntities`, ligne 307)

```nim
proc queryEntities*(world: WorldGraph, pattern: QueryPattern): seq[WorldEntity] =
  result = @[]
  let candidates =
    if pattern.etype.isSome: world.entityIndex[pattern.etype.get]
    else: toSeq(world.entities.keys)

  for id in candidates:
    let entity = world.entities[id]
    if pattern.confidenceMin.isSome:
      if entity.confidence < pattern.confidenceMin.get:
        continue
    if pattern.propertyFilter.isSome:
      let (k, v) = pattern.propertyFilter.get
      if not entity.properties.hasKey(k) or entity.properties[k] != v:
        continue
    result.add(entity)
```

**Index secondaire** : `entityIndex` regroupe les IDs par `EntityType`. Cela évite de scanner toutes les entités quand on cherche un type spécifique.

#### Mise à jour hybride (`updateHybrid`, ligne 393)

```nim
proc updateHybrid*(m17: var M17WorldState, obs: Observation) =
  # 1. Extraire les entités de l'observation
  let extracted = extractEntitiesFromObservation(obs)
  for entity in extracted:
    m17.graph.entities[entity.id] = entity

  # 2. Mettre à jour le RNN avec l'observation encodée
  let vec = encodeObservationToVector(obs, m17.rnn.cell.input_dim)
  stepRNN(m17.rnn_state, vec)
```

La mise à jour est hybride : le graphe stocke les faits explicites, le RNN encode la séquence temporelle implicite. Les deux représentations sont complémentaires.

### Idées d'amélioration (non implémentées)

1. **Attention mécanisme** : Pondérer les relations dans le graphe selon la pertinence pour la tâche actuelle (inspiration des transformers).
2. **Déduction logique** : Si `Alice` est `dans` `Bureau` et `Bureau` est `à` `Paris`, inférer que `Alice` est `à` `Paris` sans observation directe.
3. **Forgetting progressif** : Diminuer `confidence` avec le temps (exponential decay) pour simuler l'oubli des faits obsolètes.
4. **Graphe partagé multi-agents** : Plusieurs agents partagent un même `WorldGraph` via le swarm, créant une base de connaissances commune.
5. **RNN bidirectionnel** : Encoder les observations dans les deux sens (passé → futur et futur ← passé) pour capturer les causations dans les deux sens.

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 37 (Semantic Pointers), Chapitre 39 (Active Inference).*