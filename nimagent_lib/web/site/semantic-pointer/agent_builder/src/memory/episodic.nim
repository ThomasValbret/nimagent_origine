## M6b - Episodic Memory (Memoire Episodique)
## ==========================================
##
# Souvenirs autobiographiques avec binding qui-quoi-ou-quand-valence
# Integration avec M16 Semantic Pointers obligatoire
# Approche hybride: Reflection (LLM) + RAG (vectoriel)
##

import std/[tables, json, os, times, strutils, math, algorithm, options]
import ../utils/async_compat
import ../harness/harness_types
import ../harness/m16_semantic_pointers
import ../providers/base
import ../messages
import ./vector

# =============================================================================
# TYPES EPISODIC MEMORY
# =============================================================================

type
  EpisodicMemory* = ref object
    ## Memoire episodique type "souvenirs autobiographiques"
    episodes*: seq[EpisodicEntry]

    # Indexation
    by_time*: Table[string, seq[int]]      ## Index par periode temporelle
    by_valence*: Table[float, seq[int]]    ## Index par valence
    by_who*: Table[string, seq[int]]       ## Index par agent

    # M16 Integration
    episode_vectors*: Table[string, SemanticPointer]

    # Configuration
    max_episodes*: int                     ## Limite de stockage
    consolidation_threshold*: float        ## Seuil pour consolidation

    # Stats
    store_count*: int
    retrieval_count*: int
    replay_count*: int

    # LLM Integration (optionnelle)
    llm*: LLMProvider
    vector_store*: InMemoryStore
    reflection_enabled*: bool

# =============================================================================
# CONSTRUCTEUR
# =============================================================================

proc newEpisodicMemory*(maxEpisodes: int = 1000, llm: LLMProvider = nil): EpisodicMemory =
  ## Cree une nouvelle memoire episodique
  result = EpisodicMemory(
    episodes: @[],
    by_time: initTable[string, seq[int]](),
    by_valence: initTable[float, seq[int]](),
    by_who: initTable[string, seq[int]](),
    episode_vectors: initTable[string, SemanticPointer](),
    max_episodes: maxEpisodes,
    consolidation_threshold: 0.7,
    store_count: 0,
    retrieval_count: 0,
    replay_count: 0,
    llm: llm,
    vector_store: newInMemoryStore(),
    reflection_enabled: llm != nil
  )

# =============================================================================
# OPERATIONS DE BASE
# =============================================================================

proc store*(mem: EpisodicMemory, entry: EpisodicEntry) =
  ## Stocke un episode dans la memoire
  mem.episodes.add(entry)
  let idx = mem.episodes.len - 1
  mem.store_count += 1

  # Indexation par valence
  if not mem.by_valence.hasKey(entry.valence):
    mem.by_valence[entry.valence] = @[]
  mem.by_valence[entry.valence].add(idx)

  # Indexation par who
  if not mem.by_who.hasKey(entry.who):
    mem.by_who[entry.who] = @[]
  mem.by_who[entry.who].add(idx)

  # Limite de capacite (FIFO si depassement)
  if mem.episodes.len > mem.max_episodes:
    mem.episodes.delete(0)

proc retrieveSimilar*(mem: EpisodicMemory, query: string, limit: int = 5): seq[EpisodicEntry] =
  ## Recupere les episodes pertinents par similarite textuelle simple
  ## Version simplifiee: recherche par mots-cles dans what/where/who
  result = @[]
  mem.retrieval_count += 1

  let query_lower = query.toLower()
  var scored: seq[tuple[score: float, entry: EpisodicEntry]] = @[]

  for entry in mem.episodes:
    var score = 0.0
    let what_lower = entry.what.toLower()
    let where_lower = entry.where.toLower()
    let who_lower = entry.who.toLower()

    # Matching simple
    if query_lower in what_lower: score += 1.0
    if query_lower in where_lower: score += 0.5
    if query_lower in who_lower: score += 0.5

    # Bonus valence
    score += abs(entry.valence) * 0.2

    if score > 0.3:
      scored.add((score, entry))

  # Tri par score
  scored.sort(proc (a, b: auto): int = cmp(b.score, a.score))

  # Top K
  for i in 0..<min(limit, scored.len):
    result.add(scored[i].entry)

proc retrieveByTimeRange*(mem: EpisodicMemory, startTime, endTime: float): seq[EpisodicEntry] =
  ## Recupere les episodes dans une plage temporelle
  result = @[]
  for entry in mem.episodes:
    if entry.timestamp >= startTime and entry.timestamp <= endTime:
      result.add(entry)

proc retrieveByValence*(mem: EpisodicMemory, minVal, maxVal: float, limit: int = 10): seq[EpisodicEntry] =
  ## Recupere les episodes par valence (positif/negatif)
  result = @[]
  for entry in mem.episodes:
    if entry.valence >= minVal and entry.valence <= maxVal:
      result.add(entry)
      if result.len >= limit:
        break

proc clear*(mem: EpisodicMemory) =
  ## Vide la memoire episodique
  mem.episodes.setLen(0)
  mem.by_time.clear()
  mem.by_valence.clear()
  mem.by_who.clear()
  mem.episode_vectors.clear()
  mem.store_count = 0

# =============================================================================
# REFLECTION & RAG (LLM Integration)
# =============================================================================

proc learnFromEpisode*(mem: EpisodicMemory, task: string, outcome: string) {.async.} =
  ## Etape de Reflexion: demande au LLM d'analyser et extraire une lecon
  if mem.llm == nil or not mem.reflection_enabled:
    return

  let prompt = "Voici une tache que j'ai accomplie : [" & task & "].\nVoici le resultat : [" & outcome & "].\n" &
               "Extrais UNE lecon generale, universelle et concise (1 phrase maximum) pour m'ameliorer a l'avenir. " &
               "Si c'est un echec, explique ce qu'il ne faut plus faire."

  let response = await mem.llm.generate(@[Message(role: User, content: prompt)])
  let lesson = response.content

  # Cree le vecteur pour RAG
  let vec = await mem.llm.getEmbedding(task & " " & lesson)
  mem.vector_store.addDocument(Document(
    id: "ep_" & $now().toTime().toUnix(),
    content: lesson,
    metadata: "Tache originelle: " & task,
    embedding: vec
  ))

proc recall*(mem: EpisodicMemory, currentTask: string, topK: int = 2): Future[seq[string]] {.async.} =
  ## Retrouve les lecons du passe pertinentes pour la tache actuelle (RAG)
  if mem.vector_store.docs.len == 0:
    return @[]

  let vec = await mem.llm.getEmbedding(currentTask)
  let results = await mem.vector_store.search(vec, topK)

  var lessons: seq[string] = @[]
  for r in results: lessons.add(r.content)
  return lessons

# =============================================================================
# REPLAY & PLANNING
# =============================================================================

proc replayEpisode*(mem: EpisodicMemory, episodeId: string): Option[EpisodicEntry] =
  ## Rejoue un episode (simulation mentale)
  for i, entry in mem.episodes:
    if entry.episode_id == episodeId:
      mem.episodes[i].replay_count += 1
      mem.episodes[i].last_replay = epochTime()
      mem.replay_count += 1
      return some(entry)
  return none(EpisodicEntry)

proc getMostUsefulForPlanning*(mem: EpisodicMemory, context: string, limit: int = 3): seq[EpisodicEntry] =
  ## Recupere les episodes les plus utiles pour la planification
  ## Combine utilite explicite et replay count
  result = @[]
  var scored: seq[tuple[score: float, entry: EpisodicEntry]] = @[]

  for entry in mem.episodes:
    var score = entry.utility_for_planning
    score += min(0.5, entry.replay_count.float / 10.0)  # Bonus replay
    score += entry.valence * 0.1  # Bonus valence

    # Matching context simple
    if context.toLower() in entry.what.toLower():
      score += 0.5

    scored.add((score, entry))

  scored.sort(proc (a, b: auto): int = cmp(b.score, a.score))

  for i in 0..<min(limit, scored.len):
    result.add(scored[i].entry)

# =============================================================================
# PERSISTANCE
# =============================================================================

proc saveToDisk*(mem: EpisodicMemory, filepath: string) =
  ## Persiste la memoire episodique
  var episodesJson = newJArray()

  for entry in mem.episodes:
    episodesJson.add(%*{
      "timestamp": entry.timestamp,
      "episode_id": entry.episode_id,
      "who": entry.who,
      "what": entry.what,
      "where": entry.where,
      "when_field": entry.when_field,
      "valence": entry.valence,
      "replay_count": entry.replay_count,
      "last_replay": entry.last_replay,
      "utility_for_planning": entry.utility_for_planning
    })

  let data = %*{ "episodes": episodesJson }
  writeFile(filepath, data.pretty())

proc loadFromDisk*(mem: EpisodicMemory, filepath: string) =
  ## Charge la memoire episodique
  if not fileExists(filepath): return

  let data = parseFile(filepath)
  if not data.hasKey("episodes"): return

  mem.episodes.setLen(0)
  for j in data["episodes"]:
    let entry = EpisodicEntry(
      timestamp: j["timestamp"].getFloat(),
      episode_id: j["episode_id"].getStr(),
      who: j["who"].getStr(),
      what: j["what"].getStr(),
      `where`: j["where"].getStr(),
      when_field: j["when_field"].getFloat(),
      valence: j["valence"].getFloat(),
      replay_count: j["replay_count"].getInt(),
      last_replay: j["last_replay"].getFloat(),
      utility_for_planning: j["utility_for_planning"].getFloat()
    )
    mem.episodes.add(entry)

# =============================================================================
# STATISTIQUES
# =============================================================================

proc stats*(mem: EpisodicMemory): JsonNode =
  ## Statistiques de la memoire episodique
  %*{
    "episode_count": mem.episodes.len,
    "store_count": mem.store_count,
    "retrieval_count": mem.retrieval_count,
    "replay_count": mem.replay_count,
    "max_episodes": mem.max_episodes,
    "reflection_enabled": mem.reflection_enabled
  }

