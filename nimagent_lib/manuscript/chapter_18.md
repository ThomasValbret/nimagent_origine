## Chapitre 18 — Mémoire sémantique : Réseau de concepts

### 13.1. SemanticConcept, SemanticRelation

La mémoire sémantique stocke les **concepts** et leurs **relations** — comme un graphe de connaissances :

```nim
type
  SemanticConcept* = object
    name*: string
    description*: string
    activation*: float    # Niveau d'activation (0.0–1.0)
    embedding*: seq[float]

  SemanticRelation* = object
    source*: string       # Concept source
    target*: string       # Concept cible
    relationType*: string # Type (ex: "est_un", "fait_partie_de", "cause")
    weight*: float        # Poids de la relation (0.0–1.0)

  SemanticMemory* = ref object
    concepts*: Table[string, SemanticConcept]
    relations*: seq[SemanticRelation]
    vectorDim*: int
```

### 13.2. addConcept(), addRelation()

```nim
let semMem = newSemanticMemory(vectorDim = 1536)

# Ajouter des concepts
semMem.addConcept("Nim", "Langage compilé statiquement typé inspiré de Pascal et Python")
semMem.addConcept("Pascal", "Langage compilé structuré créé par Niklaus Wirth")
semMem.addConcept("Python", "Langage interprété dynamiquement typé")
semMem.addConcept("Métaprogrammation", "Technique de programmation qui génère du code")

# Ajouter des relations
semMem.addRelation("Nim", "Pascal", "inspiré_de", 0.8)
semMem.addRelation("Nim", "Python", "inspiré_de", 0.6)
semMem.addRelation("Nim", "Métaprogrammation", "supporte", 0.9)
```

### 13.3. spreadActivation() — Propagation en réseau

```nim
proc spreadActivation*(mem: SemanticMemory; maxDepth = 2)
```

Propage l'activation d'un concept aux concepts connectés — comme dans le cerveau :

```
Nim (activation: 0.9)
  ├── inspiré_de (0.8) → Pascal (activation += 0.9 × 0.8 = 0.72)
  ├── inspiré_de (0.6) → Python (activation += 0.9 × 0.6 = 0.54)
  └── supporte (0.9) → Métaprogrammation (activation += 0.9 × 0.9 = 0.81)
```

Avec `maxDepth = 2`, la propagation continue au second niveau (Pascal → ses voisins, etc.).

```nim
# Activer un concept
semMem.concepts["Nim"].activation = 1.0

# Propager
semMem.spreadActivation(maxDepth = 2)

# Vérifier les activations résultantes
for name, concept in semMem.concepts:
  if concept.activation > 0.3:
    echo name, ": activation = ", concept.activation
```

### 13.4. Exemple : Base de connaissances structurée

```nim
import nimagent

proc main() {.async.} =
  let semMem = newSemanticMemory()

  # Construire le graphe
  semMem.addConcept("Algorithmique", "Science de la conception d'algorithmes")
  semMem.addConcept("Tri", "Méthode de classement de données")
  semMem.addConcept("Quicksort", "Algorithme de tri divisé pour régner")
  semMem.addConcept("Complexité", "Mesure de performance d'un algorithme")
  semMem.addConcept("O(n log n)", "Complexité temporelle optimale pour le tri par comparaison")

  semMem.addRelation("Quicksort", "Tri", "est_un", 1.0)
  semMem.addRelation("Tri", "Algorithmique", "fait_partie_de", 0.9)
  semMem.addRelation("Quicksort", "O(n log n)", "a_complexité", 0.95)
  semMem.addRelation("O(n log n)", "Complexité", "est_une", 0.9)

  # Activer un concept et propager
  semMem.concepts["Quicksort"].activation = 1.0
  semMem.spreadActivation(maxDepth = 3)

  # Les concepts connectés sont maintenant activés
  echo "Concepts activés à partir de 'Quicksort' :"
  for name, c in semMem.concepts:
    if c.activation > 0.2:
      echo &"  {name}: {c.activation:.2f}"

  # Persistance
  semMem.saveToDisk("semantic_graph.json")

waitFor main()
```

### 13.5. Améliorations proposées

1. **Embeddings intégrés** : Quand on ajoute un concept avec LLM provider, calculer automatiquement son embedding via `getEmbedding()`.
2. **Raisonnement déductif** : Suivre les chemins du graphe pour déduire de nouvelles relations (A→B, B→C donc A→C avec certaine probabilité).
3. **Conflict detection** : Détecter les contradictions (A est X, A n'est pas X) via le réseau.
4. **Visualisation** : Exporter au format GraphViz/DOT pour visualiser le graphe de connaissances.
5. **Query naturall** : Permettre des requêtes en langage naturel sur le graphe («quels sont les concepts liés à Nim ?»).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire sémantique (`src/memory/semantic.nim`)

#### Structure du graphe

```nim
type
  ConceptNode* = object
    id*: string
    label*: string
    definition*: string
    category*: string              ## Taxonomie ("animal", "outil")
    properties*: Table[string, string]
    activation_level*: float        ## Fréquence d'accès (0–1)
    last_accessed*: float

  SemanticRelation* = object
    source_id*: string
    relation_type*: string        ## "is_a", "part_of", "causes"
    target_id*: string
    strength*: float                ## 0.0–1.0

  SemanticMemory* = ref object
    concepts*: Table[string, ConceptNode]
    relations*: seq[SemanticRelation]
    by_category*: Table[string, seq[string]]
    by_relation*: Table[string, seq[SemanticRelation]]
    symbol_table*: SymbolTable
    concept_vectors*: Table[string, SemanticPointer]
    spread_decay*: float            ## 0.3
    spread_threshold*: float        ## 0.1
```

**Spread activation** : Quand un concept est activé, son activation se propage aux voisins via les relations. La propagation suit : `activation_voisin = activation_source * strength * (1 - decay)`. Le processus s'arrête quand l'activation descend sous `spread_threshold` (0.1).

#### Recherche par similarité M16

```nim
proc findSimilarConcepts*(sm: SemanticMemory, query: string, topK: int = 5): seq[string] =
  let queryVec = encodeWord(query, sm.symbol_table)
  var scored: seq[tuple[id: string, sim: float]] = @[]
  for id, ptr_v in sm.concept_vectors:
    scored.add((id, dot(queryVec, ptr_v.vector)))
  scored.sort(proc (a, b): int = cmp(b.sim, a.sim))
  for i in 0 ..< min(topK, scored.len): result.add(scored[i].id)
```

Chaque concept est encodé en `SemanticPointer` (vecteur). La recherche est donc une simple **similarité cosinus** dans l'espace vectoriel de M16.

### Idées d'amélioration (non implémentées)

- **OWL/RDF import** : Charger une ontologie existante (ex: WordNet, DBpedia) pour bootstrapper le graphe sémantique.
- **Auto-inference** : Si A → B et B → C, inférer A → C par transitivité et ajouter la relation implicite.



---

*Voir aussi : Chapitre 17 (Épisodique), Chapitre 19 (Travail), Chapitre 20 (Procédurale).*
