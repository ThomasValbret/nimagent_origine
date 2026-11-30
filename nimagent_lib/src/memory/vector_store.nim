## Vector Store — Stockage sémantique pluggable pour mémoire épisodique et sémantique
## ==============================================================================
##
## Interface abstraite `VectorStore` avec recherche par similarité cosinus.
## Deux implémentations:
##   - InMemoryVectorStore: recherche linéaire O(n), persistance JSONL
##   - PartitionedVectorStore: index par catégorie, recherche O(n/k) moyen
##
## Zero-dependency (pas de lib externe). Une implémentation HNSW ou FAISS
## pourra remplacer InMemoryVectorStore sans toucher aux appelants.

import std/[json, os, math, algorithm, tables, strutils, locks, sequtils]

# =============================================================================
# INTERFACE ABSTRAITE
# =============================================================================

type
  Document* = object
    id*: string
    content*: string
    metadata*: string
    category*: string            ## Partition pour recherche ciblée
    embedding*: seq[float]      ## Vecteur dense (obligatoire)
    timestamp*: float            ## Création

  VectorStore* = ref object of RootObj
    ## Store abstrait. Surcharger search() et add() pour backends externes.
    dim*: int

proc cosineSimilarity*(a, b: seq[float]): float =
  ## Similarité cosinus entre deux vecteurs. -1..1 (1 = identiques)
  if a.len == 0 or b.len == 0 or a.len != b.len: return 0.0
  var dotProduct, normA, normB = 0.0
  for i in 0 ..< a.len:
    dotProduct += a[i] * b[i]
    normA += a[i] * a[i]
    normB += b[i] * b[i]
  if normA == 0.0 or normB == 0.0: return 0.0
  return dotProduct / (sqrt(normA) * sqrt(normB))

proc validateDoc*(store: VectorStore, doc: Document) =
  ## Vérifie que le document est compatible avec le store.
  if doc.embedding.len == 0:
    raise newException(ValueError, "Document " & doc.id & " has empty embedding")
  if store.dim > 0 and doc.embedding.len != store.dim:
    raise newException(ValueError, "Document " & doc.id & " dimension mismatch: got " &
                       $doc.embedding.len & ", expected " & $store.dim)

method add*(store: VectorStore, doc: Document) {.base, gcsafe.} =
  raise newException(CatchableError, "VectorStore.add not implemented")

method search*(store: VectorStore, queryEmbedding: seq[float], topK: int = 3): seq[Document] {.base, gcsafe.} =
  raise newException(CatchableError, "VectorStore.search not implemented")

method searchByCategory*(store: VectorStore, queryEmbedding: seq[float],
                         category: string, topK: int = 3): seq[Document] {.base, gcsafe.} =
  ## Par défaut: fallback sur search() complet (les backends spécialisés surchargeront)
  result = store.search(queryEmbedding, topK)
  result = result.filterIt(it.category == category)

method delete*(store: VectorStore, docId: string) {.base, gcsafe.} =
  raise newException(CatchableError, "VectorStore.delete not implemented")

method count*(store: VectorStore): int {.base, gcsafe.} =
  raise newException(CatchableError, "VectorStore.count not implemented")

# =============================================================================
# IN-MEMORY VECTOR STORE (recherche linéaire)
# =============================================================================

type
  InMemoryVectorStore* = ref object of VectorStore
    docs*: seq[Document]
    byId*: Table[string, int]      ## id -> index dans docs
    lock*: Lock

proc newInMemoryVectorStore*(dim: int = 0): InMemoryVectorStore =
  ## dim=0 accepte n'importe quelle dimension (utile en mode flexible)
  result = InMemoryVectorStore(docs: @[], dim: dim)
  initLock(result.lock)

method add*(store: InMemoryVectorStore, doc: Document) =
  store.validateDoc(doc)
  withLock store.lock:
    store.docs.add(doc)
    store.byId[doc.id] = store.docs.len - 1

method search*(store: InMemoryVectorStore, queryEmbedding: seq[float], topK: int = 3): seq[Document] =
  if queryEmbedding.len == 0: return @[]
  if store.dim > 0 and queryEmbedding.len != store.dim:
    raise newException(ValueError, "Query embedding dimension mismatch")

  var scored: seq[tuple[score: float, doc: Document]] = @[]

  withLock store.lock:
    for doc in store.docs:
      if doc.embedding.len > 0:
        let score = cosineSimilarity(queryEmbedding, doc.embedding)
        scored.add((score, doc))

  scored.sort(proc (x, y: auto): int = cmp(y.score, x.score))

  result = @[]
  for i in 0 ..< min(topK, scored.len):
    result.add(scored[i].doc)

method searchByCategory*(store: InMemoryVectorStore, queryEmbedding: seq[float],
                           category: string, topK: int = 3): seq[Document] =
  if queryEmbedding.len == 0: return @[]
  var scored: seq[tuple[score: float, doc: Document]] = @[]

  withLock store.lock:
    for doc in store.docs:
      if doc.category == category and doc.embedding.len > 0:
        let score = cosineSimilarity(queryEmbedding, doc.embedding)
        scored.add((score, doc))

  scored.sort(proc (x, y: auto): int = cmp(y.score, x.score))

  result = @[]
  for i in 0 ..< min(topK, scored.len):
    result.add(scored[i].doc)

method delete*(store: InMemoryVectorStore, docId: string) =
  withLock store.lock:
    if not store.byId.hasKey(docId): return
    let idx = store.byId[docId]
    store.docs.delete(idx)
    store.byId.del(docId)
    ## Reconstruire les index
    store.byId.clear()
    for i, d in store.docs:
      store.byId[d.id] = i

method count*(store: InMemoryVectorStore): int =
  withLock store.lock:
    return store.docs.len

proc saveToDisk*(store: InMemoryVectorStore, filepath: string) =
  ## Persiste en JSONL: une ligne JSON par document
  var lines: seq[string] = @[]
  withLock store.lock:
    for d in store.docs:
      lines.add($(%*{
        "id": d.id,
        "content": d.content,
        "metadata": d.metadata,
        "category": d.category,
        "embedding": d.embedding,
        "timestamp": d.timestamp
      }))
  writeFile(filepath, lines.join("\n") & "\n")

proc loadFromDisk*(filepath: string; dim: int = 0): InMemoryVectorStore =
  ## Charge depuis JSONL
  result = newInMemoryVectorStore(dim)
  if not fileExists(filepath): return result

  for line in filepath.lines:
    if line.len == 0: continue
    let j = parseJson(line)
    var emb: seq[float] = @[]
    if j.hasKey("embedding") and j["embedding"].kind == JArray:
      for v in j["embedding"]: emb.add(v.getFloat())
    let doc = Document(
      id: j["id"].getStr(),
      content: j["content"].getStr(),
      metadata: j["metadata"].getStr(),
      category: if j.hasKey("category"): j["category"].getStr() else: "",
      embedding: emb,
      timestamp: if j.hasKey("timestamp"): j["timestamp"].getFloat() else: 0.0
    )
    result.add(doc)

# =============================================================================
# PARTITIONED VECTOR STORE (index par catégorie)
# =============================================================================

type
  PartitionedVectorStore* = ref object of VectorStore
    partitions*: Table[string, InMemoryVectorStore]
    allDocs*: InMemoryVectorStore   ## Pour search() global
    lock*: Lock

proc newPartitionedVectorStore*(dim: int = 0): PartitionedVectorStore =
  result = PartitionedVectorStore(
    partitions: initTable[string, InMemoryVectorStore](),
    allDocs: newInMemoryVectorStore(dim)
  )
  initLock(result.lock)

method add*(store: PartitionedVectorStore, doc: Document) =
  store.allDocs.add(doc)
  withLock store.lock:
    let cat = if doc.category == "": "default" else: doc.category
    if not store.partitions.hasKey(cat):
      store.partitions[cat] = newInMemoryVectorStore(store.dim)
    store.partitions[cat].add(doc)

method search*(store: PartitionedVectorStore, queryEmbedding: seq[float], topK: int = 3): seq[Document] =
  return store.allDocs.search(queryEmbedding, topK)

method searchByCategory*(store: PartitionedVectorStore, queryEmbedding: seq[float],
                         category: string, topK: int = 3): seq[Document] =
  withLock store.lock:
    if store.partitions.hasKey(category):
      return store.partitions[category].search(queryEmbedding, topK)
  return @[]

method delete*(store: PartitionedVectorStore, docId: string) =
  store.allDocs.delete(docId)
  withLock store.lock:
    for cat, partition in store.partitions:
      partition.delete(docId)

method count*(store: PartitionedVectorStore): int =
  return store.allDocs.count()

proc saveToDisk*(store: PartitionedVectorStore, filepath: string) =
  ## Persiste toutes les partitions + le global
  store.allDocs.saveToDisk(filepath)

proc loadPartitionedFromDisk*(filepath: string; dim: int = 0): PartitionedVectorStore =
  result = newPartitionedVectorStore(dim)
  if not fileExists(filepath): return result
  for line in filepath.lines:
    if line.len == 0: continue
    let j = parseJson(line)
    var emb: seq[float] = @[]
    if j.hasKey("embedding") and j["embedding"].kind == JArray:
      for v in j["embedding"]: emb.add(v.getFloat())
    let doc = Document(
      id: j["id"].getStr(),
      content: j["content"].getStr(),
      metadata: j["metadata"].getStr(),
      category: if j.hasKey("category"): j["category"].getStr() else: "",
      embedding: emb,
      timestamp: if j.hasKey("timestamp"): j["timestamp"].getFloat() else: 0.0
    )
    result.add(doc)
