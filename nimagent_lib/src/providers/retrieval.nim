## Retrieval & Embedding Providers — Moteurs RAG pluggables
## ==============================================================================
##
## Fournit une abstraction unifiee pour les reseaux d'embedding et la recherche
## vectorielle. Permet de basculer de backend a posteriori (LLM, local, hybride).
##
## Contraintes:
##   - Jamais bloquant: toutes les operations critiques sont async.
##   - Survivabilite: fallback local / texte si le backend distant est KO.
##   - Zero-dependency externe: implementations par defaut en pur Nim.

import std/[tables, times, math, locks]
import ../utils/async_compat
import ../runtime/trace
import ./base
import ../memory/vector_store

# =============================================================================
# ENUMERATIONS : types et sous-types de reseaux d'embedding
# =============================================================================

type
  EmbeddingBackendKind* = enum
    ## Famille de backend produisant des vecteurs denses
    ebkLLM,           ## Backend LLM (OpenAI, Ollama, Anthropic, etc.)
    ebkLocal,         ## Modele local CPU (sentence-transformers, onnx, etc.)
    ebkHybrid,        ## Combinaison ponderee de plusieurs sources
    ebkNull           ## Fallback zero-overhead (vecteurs nuls)

  EmbeddingModelFamily* = enum
    ## Sous-familles pour differencier les capacites
    emfUnknown,
    emfOpenAI_Small,  ## text-embedding-3-small (1536-dim)
    emfOpenAI_Large,  ## text-embedding-3-large (3072-dim)
    emfOllama,        ## Modele Ollama local (dim variable)
    emfBertStyle,     ## BERT/SBERT-like (384/768-dim)
    emfClipStyle      ## Multimodal texte+image

  RetrievalStoreKind* = enum
    ## Type d'index de stockage vectoriel
    rskInMemory,      ## Recherche lineaire O(n) pur Nim
    rskPartitioned,   ## Index par categorie O(n/k)
    rskHNSW,          ## HNSW (a brancher via binding futur)
    rskFaiss          ## FAISS (a brancher via binding futur)

# =============================================================================
# INTERFACE ABSTRAITE : EmbeddingProvider
# =============================================================================

type
  EmbeddingProvider* = ref object of RootObj
    ## Provider abstrait d'embeddings. Surcharger getEmbedding et search.
    kind*: EmbeddingBackendKind
    modelFamily*: EmbeddingModelFamily
    dim*: int
    alive*: bool

  EmbeddingResult* = object
    ## Resultat d'un embedding: vecteur + metadata
    vector*: seq[float]
    modelFamily*: EmbeddingModelFamily
    latencyMs*: float
    cached*: bool

  RetrievalResult* = object
    ## Resultat d'une recherche RAG
    documents*: seq[Document]
    totalSearched*: int
    latencyMs*: float
    fallbackUsed*: bool

# --- Methodes abstraites ---

method getEmbedding*(provider: EmbeddingProvider, text: string): Future[EmbeddingResult] {.base, async, gcsafe.} =
  ## Transforme un texte en vecteur dense. Doit etre non-bloquant.
  raise newException(CatchableError, "EmbeddingProvider.getEmbedding not implemented")

method getBatchEmbeddings*(provider: EmbeddingProvider, texts: seq[string]): Future[seq[EmbeddingResult]] {.base, async, gcsafe.} =
  ## Batch embedding pour performance. Defaut: sequential fallback.
  result = @[]
  for t in texts:
    let emb = await provider.getEmbedding(t)
    result.add(emb)

method search*(provider: EmbeddingProvider, query: string, topK: int = 3): Future[RetrievalResult] {.base, async, gcsafe.} =
  ## Recherche "end-to-end": embed la query + search dans le store interne.
  raise newException(CatchableError, "EmbeddingProvider.search not implemented")

method addToIndex*(provider: EmbeddingProvider, doc: Document): Future[bool] {.base, async, gcsafe.} =
  ## Ajoute un document au store vectoriel interne du provider.
  return true

method isAlive*(provider: EmbeddingProvider): Future[bool] {.base, async, gcsafe.} =
  ## Health-check. Defaut: true.
  return true

method setBackendKind*(provider: EmbeddingProvider, kind: EmbeddingBackendKind) {.base.} =
  ## Change le type de backend a posteriori (hook pour controle user interne).
  provider.kind = kind

method setModel*(provider: EmbeddingProvider, model: string) {.base.} =
  ## Change le modele a posteriori (hook pour controle user interne).
  discard

method setLLMProvider*(provider: EmbeddingProvider, llm: LLMProvider) {.base.} =
  ## Injecte / remplace le LLM sous-jacent.
  discard

method flushCache*(provider: EmbeddingProvider) {.base.} =
  ## Vide le cache d'embeddings (si applicable).
  discard

# =============================================================================
# IMPLEMENTATION LLM-BASED (delegation vers LLMProvider)
# =============================================================================

type
  LLMEmbeddingProvider* = ref object of EmbeddingProvider
    llm*: LLMProvider
    storeKind*: RetrievalStoreKind
    vectorStore*: VectorStore
    storeLock*: Lock

proc newLLMEmbeddingProvider*(llm: LLMProvider, storeKind: RetrievalStoreKind = rskInMemory, dim: int = 0): LLMEmbeddingProvider =
  ## Cree un provider d'embedding delegue au LLM avec store vectoriel integre.
  result = LLMEmbeddingProvider(
    kind: ebkLLM,
    modelFamily: emfUnknown,
    dim: dim,
    alive: true,
    llm: llm,
    storeKind: storeKind
  )
  case storeKind:
    of rskInMemory:
      result.vectorStore = newInMemoryVectorStore(dim)
    of rskPartitioned:
      result.vectorStore = newPartitionedVectorStore(dim)
    else:
      result.vectorStore = newInMemoryVectorStore(dim)
  initLock(result.storeLock)

method getEmbedding*(provider: LLMEmbeddingProvider, text: string): Future[EmbeddingResult] {.async, gcsafe.} =
  if provider.llm == nil:
    return EmbeddingResult(vector: @[], modelFamily: emfUnknown, latencyMs: 0.0, cached: false)
  let t0 = epochTime()
  try:
    let vec = await provider.llm.getEmbedding(text)
    let dt = (epochTime() - t0) * 1000.0
    return EmbeddingResult(vector: vec, modelFamily: provider.modelFamily, latencyMs: dt, cached: false)
  except Exception:
    provider.alive = false
    return EmbeddingResult(vector: @[], modelFamily: emfUnknown, latencyMs: 0.0, cached: false)

method search*(provider: LLMEmbeddingProvider, query: string, topK: int = 3): Future[RetrievalResult] {.async, gcsafe.} =
  let t0 = epochTime()
  let emb = await provider.getEmbedding(query)
  if emb.vector.len == 0 or provider.vectorStore == nil:
    return RetrievalResult(documents: @[], totalSearched: provider.vectorStore.count(), latencyMs: 0.0, fallbackUsed: true)

  let docs = provider.vectorStore.search(emb.vector, topK)
  let dt = (epochTime() - t0) * 1000.0
  return RetrievalResult(documents: docs, totalSearched: provider.vectorStore.count(), latencyMs: dt, fallbackUsed: false)

method addToIndex*(provider: LLMEmbeddingProvider, doc: Document): Future[bool] {.async, gcsafe.} =
  if provider.vectorStore == nil: return false
  withLock provider.storeLock:
    provider.vectorStore.add(doc)
  return true

method isAlive*(provider: LLMEmbeddingProvider): Future[bool] {.async, gcsafe.} =
  if provider.llm == nil: return false
  return await provider.llm.isAlive()

method setModel*(provider: LLMEmbeddingProvider, model: string) =
  if provider.llm != nil:
    provider.llm.setModel(model)

method setLLMProvider*(provider: LLMEmbeddingProvider, llm: LLMProvider) =
  provider.llm = llm
  provider.alive = true

# =============================================================================
# IMPLEMENTATION LOCAL (stub / survie)
# =============================================================================

type
  LocalEmbeddingProvider* = ref object of EmbeddingProvider
    store*: InMemoryVectorStore
    randomDim*: int

proc newLocalEmbeddingProvider*(dim: int = 384): LocalEmbeddingProvider =
  ## Provider "local" pur Nim: embeddings pseudo-aleatoires mais deterministes
  ## (hash du texte). Ne necessite aucun reseau externe. Utile en mode survie.
  result = LocalEmbeddingProvider(
    kind: ebkLocal,
    modelFamily: emfBertStyle,
    dim: dim,
    alive: true,
    store: newInMemoryVectorStore(dim),
    randomDim: dim
  )

proc hashToVector*(text: string, dim: int): seq[float] =
  ## Genere un vecteur pseudo-deterministe a partir d'un hash local.
  ## Permet une recherche locale coherente sans dependance externe.
  var h = 0u32
  for c in text: h = h * 31u32 + uint32(ord(c))
  let seed = float(h mod 100000u32) / 100000.0
  result = newSeq[float](dim)
  for i in 0 ..< dim:
    let x = sin(seed * float(i + 1) * 17.0) * cos(seed * float(i + 1) * 31.0)
    result[i] = x

method getEmbedding*(provider: LocalEmbeddingProvider, text: string): Future[EmbeddingResult] {.async, gcsafe.} =
  let vec = hashToVector(text, provider.randomDim)
  return EmbeddingResult(vector: vec, modelFamily: emfBertStyle, latencyMs: 0.0, cached: true)

method search*(provider: LocalEmbeddingProvider, query: string, topK: int = 3): Future[RetrievalResult] {.async, gcsafe.} =
  let emb = await provider.getEmbedding(query)
  let docs = provider.store.search(emb.vector, topK)
  return RetrievalResult(documents: docs, totalSearched: provider.store.count(), latencyMs: 0.0, fallbackUsed: false)

method addToIndex*(provider: LocalEmbeddingProvider, doc: Document): Future[bool] {.async, gcsafe.} =
  provider.store.add(doc)
  return true

# =============================================================================
# IMPLEMENTATION HYBRIDE (combinaison + fallback auto)
# =============================================================================

type
  HybridRetrievalProvider* = ref object of EmbeddingProvider
    primary*: EmbeddingProvider    ## LLM ou haute qualite
    secondary*: EmbeddingProvider  ## Local / survie
    autoFallback*: bool            ## Bascule auto si primary KO
    primaryWeight*: float          ## Poids fusion (0..1)

proc newHybridRetrievalProvider*(primary, secondary: EmbeddingProvider): HybridRetrievalProvider =
  result = HybridRetrievalProvider(
    kind: ebkHybrid,
    modelFamily: emfUnknown,
    dim: primary.dim,
    alive: true,
    primary: primary,
    secondary: secondary,
    autoFallback: true,
    primaryWeight: 0.8
  )

method getEmbedding*(provider: HybridRetrievalProvider, text: string): Future[EmbeddingResult] {.async, gcsafe.} =
  if provider.primary != nil and provider.primary.alive:
    let emb = await provider.primary.getEmbedding(text)
    if emb.vector.len > 0:
      provider.alive = true
      return emb
  if provider.autoFallback and provider.secondary != nil:
    provider.alive = true
    return await provider.secondary.getEmbedding(text)
  provider.alive = false
  return EmbeddingResult(vector: @[], modelFamily: emfUnknown, latencyMs: 0.0, cached: false)

method search*(provider: HybridRetrievalProvider, query: string, topK: int = 3): Future[RetrievalResult] {.async, gcsafe.} =
  let t0 = epochTime()
  var docs: seq[Document] = @[]
  var fallback = false
  var searched = 0

  if provider.primary != nil and provider.primary.alive:
    let r = await provider.primary.search(query, topK)
    docs = r.documents
    searched = r.totalSearched
    if r.fallbackUsed or docs.len == 0:
      fallback = true

  if (fallback or docs.len == 0) and provider.secondary != nil:
    let r2 = await provider.secondary.search(query, topK)
    docs = r2.documents
    searched += r2.totalSearched
    fallback = true

  let dt = (epochTime() - t0) * 1000.0
  return RetrievalResult(documents: docs, totalSearched: searched, latencyMs: dt, fallbackUsed: fallback)

method addToIndex*(provider: HybridRetrievalProvider, doc: Document): Future[bool] {.async, gcsafe.} =
  var ok = false
  if provider.primary != nil:
    ok = await provider.primary.addToIndex(doc)
  if provider.secondary != nil:
    let secOk = await provider.secondary.addToIndex(doc)
    if not secOk:
      traceError("retrieval", "secondary.addToIndex failed for doc: " & doc.id)
  return ok

method isAlive*(provider: HybridRetrievalProvider): Future[bool] {.async, gcsafe.} =
  var p = false
  if provider.primary != nil: p = await provider.primary.isAlive()
  var s = false
  if provider.secondary != nil: s = await provider.secondary.isAlive()
  provider.alive = p or s
  return provider.alive

method setLLMProvider*(provider: HybridRetrievalProvider, llm: LLMProvider) =
  if provider.primary != nil:
    provider.primary.setLLMProvider(llm)

method setModel*(provider: HybridRetrievalProvider, model: string) =
  if provider.primary != nil:
    provider.primary.setModel(model)

method flushCache*(provider: HybridRetrievalProvider) =
  if provider.primary != nil: provider.primary.flushCache()
  if provider.secondary != nil: provider.secondary.flushCache()

# =============================================================================
# REGISTRY : gestion des providers modifiables a posteriori
# =============================================================================

type
  RetrievalRegistry* = ref object
    providers*: Table[string, EmbeddingProvider]
    activeId*: string
    lock*: Lock

proc newRetrievalRegistry*(): RetrievalRegistry =
  result = RetrievalRegistry(
    providers: initTable[string, EmbeddingProvider](),
    activeId: "",
    lock: Lock()
  )
  initLock(result.lock)

proc register*(reg: RetrievalRegistry, id: string, provider: EmbeddingProvider) =
  withLock reg.lock:
    reg.providers[id] = provider
    if reg.activeId == "":
      reg.activeId = id

proc unregister*(reg: RetrievalRegistry, id: string) =
  withLock reg.lock:
    reg.providers.del(id)
    if reg.activeId == id:
      reg.activeId = ""

proc switchTo*(reg: RetrievalRegistry, id: string) =
  withLock reg.lock:
    if reg.providers.hasKey(id):
      reg.activeId = id

proc getActive*(reg: RetrievalRegistry): EmbeddingProvider =
  withLock reg.lock:
    if reg.activeId != "" and reg.providers.hasKey(reg.activeId):
      return reg.providers[reg.activeId]
    return nil

proc getProvider*(reg: RetrievalRegistry, id: string): EmbeddingProvider =
  withLock reg.lock:
    if reg.providers.hasKey(id):
      return reg.providers[id]
    return nil

proc listProviders*(reg: RetrievalRegistry): seq[string] =
  withLock reg.lock:
    result = @[]
    for k in reg.providers.keys:
      result.add(k)

proc updateProvider*(reg: RetrievalRegistry, id: string, provider: EmbeddingProvider) =
  ## Remplace un provider existant a posteriori (controle user interne).
  withLock reg.lock:
    reg.providers[id] = provider
    if reg.activeId == id:
      reg.providers[id].alive = true
