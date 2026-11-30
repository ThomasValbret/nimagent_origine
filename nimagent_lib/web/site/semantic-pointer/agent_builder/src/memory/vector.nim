# Interface pour la mémoire à long terme (RAG)
import ../utils/async_compat
import std/[strutils, math, algorithm]

type
  Document* = object
    id*: string
    content*: string
    metadata*: string
    embedding*: seq[float] # ACTIVÉ : Vecteur mathématique pour la recherche sémantique

  VectorStore* = ref object of RootObj

# --- Mathématiques du RAG ---
proc cosineSimilarity*(a, b: seq[float]): float =
  # Calcule la proximité sémantique entre deux vecteurs (de -1.0 à 1.0)
  if a.len == 0 or b.len == 0 or a.len != b.len: return 0.0
  var dotProduct, normA, normB = 0.0
  for i in 0 ..< a.len:
    dotProduct += a[i] * b[i]
    normA += a[i] * a[i]
    normB += b[i] * b[i]
  if normA == 0.0 or normB == 0.0: return 0.0
  return dotProduct / (sqrt(normA) * sqrt(normB))

# Méthodes de base pour le VectorStore
method addDocument*(store: VectorStore, doc: Document) {.base.} =
  raise newException(CatchableError, "À implémenter par la DB spécifique (Chroma, Qdrant, etc.)")

method search*(store: VectorStore, queryEmbedding: seq[float],
    topK: int = 3): Future[seq[Document]] {.base, async.} =
  # Recherche les K documents les plus sémantiquement proches du vecteur de requête
  raise newException(CatchableError, "À implémenter par la DB spécifique")

# --- Implémentation basique (In-Memory) pour tester le concept ---

type
  InMemoryStore* = ref object of VectorStore
    docs*: seq[Document]

proc newInMemoryStore*(): InMemoryStore =
  InMemoryStore(docs: @[])

method addDocument*(store: InMemoryStore, doc: Document) =
  store.docs.add(doc)

method search*(store: InMemoryStore, queryEmbedding: seq[float],
    topK: int = 3): Future[seq[Document]] {.async.} =
  # Recherche par Distance Cosinus ultra-rapide
  var scoredDocs: seq[tuple[score: float, doc: Document]] = @[]

  for doc in store.docs:
    if doc.embedding.len > 0:
      let score = cosineSimilarity(queryEmbedding, doc.embedding)
      scoredDocs.add((score, doc))

  # On trie les résultats du plus pertinent au moins pertinent
  scoredDocs.sort(proc (x, y: tuple[score: float, doc: Document]): int =
    cmp(y.score, x.score)
  )

  var results: seq[Document] = @[]
  for i in 0 ..< min(topK, scoredDocs.len):
    results.add(scoredDocs[i].doc)

  return results

import std/[json, os]

proc saveToDisk*(store: InMemoryStore, filepath: string) =
  # Persiste la base de connaissances vectorielle/sémantique dans un JSON.
  var jDocs = newJArray()
  for d in store.docs:
    var jEmb = newJArray()
    for v in d.embedding: jEmb.add(%v)
    jDocs.add(%*{"id": d.id, "content": d.content, "metadata": d.metadata,
        "embedding": jEmb})
  writeFile(filepath, jDocs.pretty())

proc loadStoreFromDisk*(filepath: string): InMemoryStore =
  # Restaure la mémoire sémantique.
  var store = newInMemoryStore()
  if not fileExists(filepath): return store
  let data = parseFile(filepath)
  for j in data:
    var emb: seq[float] = @[]
    if j.hasKey("embedding") and j["embedding"].kind == JArray:
      for v in j["embedding"]: emb.add(v.getFloat())

    store.addDocument(Document(
      id: j["id"].getStr(),
      content: j["content"].getStr(),
      metadata: j["metadata"].getStr(),
      embedding: emb
    ))
  return store

# ── Safe wrappers (never crash, return default on failure) ──

proc safeAddDocument*(store: InMemoryStore, doc: Document): Future[
    bool] {.async.} =
  ## Safe wrapper: adds a document, returns true on success, false on failure.
  try:
    store.addDocument(doc)
    return true
  except Exception:
    return false

proc safeSearch*(store: InMemoryStore, queryEmbedding: seq[float],
    topK: int = 3): Future[seq[Document]] {.async.} =
  ## Safe wrapper: searches the store, returns empty seq on failure.
  try:
    return await store.search(queryEmbedding, topK)
  except Exception:
    return @[]

proc safeSaveToDisk*(store: InMemoryStore, filepath: string): Future[
    bool] {.async.} =
  ## Safe wrapper: saves to disk, returns true on success, false on failure.
  try:
    store.saveToDisk(filepath)
    return true
  except Exception:
    return false
