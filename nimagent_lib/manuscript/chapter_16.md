## Chapitre 16 — Mémoire vectorielle : Recherche sémantique

### 11.1. Document — Structure et champs

```nim
type
  Document* = object
    id*: string        # Identifiant unique (ex: "doc_42")
    content*: string   # Contenu textuel
    metadata*: string  # Métadonnées (tags, source, date…)
    embedding*: seq[float]  # Vecteur sémantique (vide si pas encore embeddé)
```

Un `Document` est l'unité de stockage de la base de connaissances vectorielle. Le champ `embedding` optionnel permet la recherche par similarité cosinus.

### 11.2. VectorStore et InMemoryStore

```nim
type
  VectorStore* = ref object of RootObj   # Classe abstraite

  InMemoryStore* = ref object of VectorStore
    docs*: seq[Document]                  # Stockage en mémoire
```

`VectorStore` est la classe abstraite que les backends spécifiques (ChromaDB, Qdrant…) implémenteront. `InMemoryStore` est l'implémentation intégrée — simple et rapide, mais limitée à la RAM.

### 11.3. cosineSimilarity() — Mathématiques du RAG

```nim
proc cosineSimilarity*(a, b: seq[float]): float
```

La similarité cosinus mesure la proximité angulaire entre deux vecteurs :

```
           a · b            Σ(aᵢ × bᵢ)
cos(θ) = ─────── = ─────────────────────
          |a|×|b|    √(Σaᵢ²) × √(Σbᵢ²)
```

Résultat entre -1.0 (opposé) et 1.0 (identique). Pour les embeddings, on attend typiquement des valeurs entre 0.5 et 1.0 pour des textes similaires.

```nim
let sim = cosineSimilarity(vecA, vecB)
if sim > 0.8:
  echo "Très similaires !"
```

### 11.4. addDocument(), search() — Indexation et requête

```nim
# Ajouter un document
store.addDocument(Document(
  id: "doc_1",
  content: "Nim est un langage compilé statiquement typé.",
  metadata: "source:wikipedia",
  embedding: await provider.getEmbedding("Nim est un langage compilé...")
))

# Rechercher les K documents les plus similaires
let query = "langage de programmation typé"
let queryVec = await provider.getEmbedding(query)
let results = await store.search(queryVec, topK = 3)
for r in results:
  echo r.id, ": ", r.content[0..<60]
```

### 11.5. Persistance : saveToDisk(), loadStoreFromDisk()

```nim
# Sauvegarder toute la base vectorielle
store.saveToDisk("knowledge_base.json")
# Format: JSON array avec id, content, metadata, embedding (floats)

# Recharger
let store = loadStoreFromDisk("knowledge_base.json")
```

### 11.6. Wrappers sûrs : safeAddDocument(), safeSearch(), safeSaveToDisk()

Ces wrappers ne lèvent jamais d'exception — ils retournent une valeur par défaut en cas d'erreur :

```nim
# Ajout sûr (retourne true/false)
let ok = await safeAddDocument(store, doc)

# Recherche sûre (retourne seq[] vide en cas d'erreur)
let results = await safeSearch(store, queryVec, topK = 3)

# Sauvegarde sûre (retourne true/false)
let saved = await safeSaveToDisk(store, "backup.json")
```

Utilisés par la mémoire Letta pour garantir que les opérations d'archivage ne crashent jamais l'agent.

### 11.7. Exemple complet : Base de connaissances vectorielle

```nim
import nimagent

proc main() {.async.} =
  let provider = newOllamaProvider()
  let store = newInMemoryStore()

  # Indexer des documents
  let docs = @[
    "Nim est un langage compilé avec une syntaxe inspirée de Pascal et Python.",
    "Le système de macros de Nim permet la métaprogrammation à la compilation.",
    "Nim supporte l'async natif via le module asyncdispatch ou Chronos.",
    "Python est un langage interprété typé dynamiquement.",
    "Rust est un langage compilé avec un système de borrow checker.",
  ]

  for i, text in docs:
    let vec = await safeGetEmbedding(provider, text)
    store.addDocument(Document(
      id: "doc_" & $i,
      content: text,
      metadata: "source:manual",
      embedding: vec
    ))

  # Sauvegarder
  store.saveToDisk("nim_knowledge.json")

  # Requête sémantique
  let query = "Comment fonctionne l'async en Nim ?"
  let queryVec = await safeGetEmbedding(provider, query)
  let results = await store.search(queryVec, topK = 2)

  echo "Résultats les plus pertinents :"
  for r in results:
    echo "  [", r.id, "] ", r.content

  # Utiliser dans un agent
  let agent = newAgent("ExpertNim", provider)
  let rag = "Documentation pertinente:\n" & results[0].content
  agent.memory.addMessage(Message(role: User, content: query))
  let contexte = agent.memory.buildContext(ragContext = rag)
  let reponse = await agent.provider.generate(contexte)
  echo "\nRéponse RAG: ", reponse.content

waitFor main()
```

### 11.8. Améliorations proposées

1. **ChromaDB / Qdrant backend** : Implémenter `VectorStore` pour des bases vectorielles externes. Des centaines de milliers de documents sans problème de RAM.
2. **HNSW indexing** : Remplacer la recherche linéaire (O(n)) par un index HNSW (O(log n)) pour les grandes bases.
3. **Embeddings locaux** : Intégrer un modèle d'embedding local (via Ollama ou ONNX) pour éviter les appels réseau.
4. **Metadata filtering** : Ajouter `search(queryVec, topK, filter = {"source": "wikipedia"})` pour filtrer par métadonnées.
5. **Batch embedding** : `getEmbedding(seq[string])` pour embedder plusieurs documents en un appel.
6. **Versioning** : Gérer les versions des embeddings (quand le modèle change, les vecteurs anciens deviennent incompatibles).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 11

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 15 (Mémoire basique), Chapitre 17 (Épisodique), Chapitre 18 (Sémantique).*
