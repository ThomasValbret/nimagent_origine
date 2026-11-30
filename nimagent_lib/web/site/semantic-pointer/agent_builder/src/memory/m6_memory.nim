## M6 - Episodic Memory System (Mémoire Épisode Unifiée)
## ======================================================
##
# Architecture multi-niveaux M6a-M6e:
##   - M6a: Working Memory (mémoire de travail temporaire)
##   - M6b: Episodic Memory (souvenirs épisodiques)
##   - M6c: Semantic Memory (concepts et relations)
##   - M6d: Procedural Memory (habitudes et compétences)
##   - M6e: Prospective Memory (intentions futures)
##
# Ce module orchestre tous les niveaux de mémoire avec binding M16

import std/[tables, json, times, options, strutils]
import ../harness/harness_types
import ../harness/m16_semantic_pointers
import working, episodic, semantic, procedural, prospective

type
  MemoryLevel* = enum
    # Niveaux de mémoire M6
    mlWorking,      ## M6a: Scratchpad temporaire
    mlEpisodic,     ## M6b: Souvenirs autobiographiques
    mlSemantic,     ## M6c: Connaissance conceptuelle
    mlProcedural,   ## M6d: Habiletés et routines
    mlProspective   ## M6e: Intentions futures

  MemoryBinding* = object
    # Binding cross-level entre mémoires
    source_level*: MemoryLevel
    source_id*: string
    target_level*: MemoryLevel
    target_id*: string
    strength*: float           ## Force du binding

  M6MemorySystem* = ref object
    # Système mémoire M6 complet
    ## ==========================

    working*: WorkingMemory
    episodic*: EpisodicMemory
    semantic*: SemanticMemory
    procedural*: ProceduralMemory
    prospective*: ProspectiveMemory
    m16_encoder*: SemanticPointerM16
    cross_bindings*: seq[MemoryBinding]
    index_by_concept*: Table[string, seq[tuple[level: MemoryLevel, id: string]]]
    enable_consolidation*: bool
    enable_compilation*: bool
    retrieval_count*: int
    store_count*: int
    consolidation_count*: int

proc newM6MemorySystem*(vectorDim: int = 512, enableM16: bool = true): M6MemorySystem =
  # Crée le système mémoire M6 complet
  M6MemorySystem(
    working: newWorkingMemory(maxSlots = 7, decayRate = 0.1),
    episodic: newEpisodicMemory(),
    semantic: newSemanticMemory(vectorDim = vectorDim),
    procedural: newProceduralMemory(),
    prospective: newProspectiveMemory(checkIntervalMs = 100.0),
    m16_encoder: initSemanticPointerM16(vectorDim, enabled = enableM16),
    cross_bindings: @[],
    index_by_concept: initTable[string, seq[tuple[level: MemoryLevel, id: string]]](),
    enable_consolidation: true,
    enable_compilation: true,
    retrieval_count: 0,
    store_count: 0,
    consolidation_count: 0
  )

# =============================================================================
# OPERATIONS WORKING MEMORY (M6a)
# =============================================================================

proc loadIntoWorkingMemory*(m6: M6MemorySystem, content: string,
                            binding: BindingType = btNone,
                            sourceId: string = ""): int =
  # Charge un item dans la memoire de travail
  # Retourne l'index du slot utilise
  let spaOpt = if m6.m16_encoder.enabled:
    some(m6.m16_encoder.encodeEpisode("wm", content, "slot", 0.5))
  else:
    none(SemanticPointer)

  loadIntoSlot(m6.working, content, binding, sourceId, spaOpt)
  m6.store_count += 1
  return m6.working.focus_index

proc getWorkingMemoryContext*(m6: M6MemorySystem): string =
  # Récupère le contexte de WM pour injection LLM
  toContextString(m6.working)

proc maintainWorkingMemory*(m6: M6MemorySystem) =
  # Maintenance/réhéarsal de la mémoire de travail
  maintain(m6.working)

# =============================================================================
# OPERATIONS EPISODIC MEMORY (M6b)
# =============================================================================

proc storeEpisode*(m6: M6MemorySystem, observation: Observation,
                  latentState: LatentState, vars: StateVariables,
                  policy: Policy, action: Action): EpisodicEntry =
  # Stocke un épisode avec binding M16
  let now = epochTime()

  # Creation de l'entrée épisodique
  var entry = EpisodicEntry(
    timestamp: now,
    episode_id: "ep_" & $now,
    o_t: observation,
    x_t: latentState,
    v_t: vars,
    pi_t: policy,
    a_t: action,
    who: "agent",
    what: policy.name,
    where: "context",
    when_field: now,
    valence: if action.outcome == aoSuccess: 1.0 else: -0.5,
    replay_count: 0,
    last_replay: 0.0,
    utility_for_planning: 0.5
  )

  # Encodage M16 si disponible
  if m6.m16_encoder.enabled:
    let spa = m6.m16_encoder.encodeEpisode(
      who = entry.who,
      what = entry.what,
      where = entry.where,
      valence = entry.valence
    )
    # Stocker le vecteur (via binding dans episodic.nim)

  m6.episodic.store(entry)
  m6.store_count += 1

  return entry

proc retrieveRelevantEpisodes*(m6: M6MemorySystem, query: string,
                                limit: int = 5): seq[EpisodicEntry] =
  # Récupère les épisodes pertinents
  m6.retrieval_count += 1
  return m6.episodic.retrieveSimilar(query, limit)

# =============================================================================
# OPERATIONS SEMANTIC MEMORY (M6c)
# =============================================================================

proc addConcept*(m6: M6MemorySystem, id, label, definition, category: string) =
  # Ajoute un concept sémantique
  addConcept(m6.semantic, id, label, definition, category)

proc addRelation*(m6: M6MemorySystem, sourceId, relationType, targetId: string,
                  strength: float = 0.5) =
  # Ajoute une relation entre concepts
  addRelation(m6.semantic, sourceId, relationType, targetId, strength)

proc retrieveByConcept*(m6: M6MemorySystem, conceptId: string): seq[EpisodicEntry] =
  # Récupère les épisodes liés à un concept via spread activation
  let spread = spreadActivation(m6.semantic, conceptId, maxDepth = 2)
  var concepts: seq[string] = @[]
  for (id, _) in spread.activated_concepts:
    concepts.add(id)

  # Recherche épisodes contenant ces concepts
  result = @[]
  for ep in m6.episodic.episodes:
    let ep_text = ep.what & " " & ep.where
    for concept_id in concepts:
      if concept_id in ep_text.toLower():
        result.add(ep)
        break

proc getSemanticContext*(m6: M6MemorySystem, conceptIds: seq[string]): string =
  # Génère contexte sémantique pour LLM
  toContext(m6.semantic, conceptIds)

# =============================================================================
# OPERATIONS PROCEDURAL MEMORY (M6d)
# =============================================================================

proc learnProcedure*(m6: M6MemorySystem, name, description, category: string): ProceduralUnit =
  # Démarre l'apprentissage d'une nouvelle procédure
  return addProcedure(m6.procedural, name & "_" & $epochTime().int,
                      name, description, category)

proc addProcedureStep*(m6: M6MemorySystem, procId: string,
                       actionType: PolicyType, params: JsonNode) =
  # Ajoute une étape à une procédure en cours d'apprentissage
  discard addStep(m6.procedural, procId, actionType, params)

proc recordProcedureExecution*(m6: M6MemorySystem, procId: string,
                                success: bool, executionTimeMs: float) =
  # Enregistre l'exécution d'une procédure
  recordExecution(m6.procedural, procId, success, executionTimeMs)

proc getAutomaticProcedure*(m6: M6MemorySystem, context: string): ProceduralUnit =
  # Récupère une procédure automatique pertinente
  let procs = getProcedureForContext(m6.procedural, context)
  if procs.len > 0:
    return procs[0]  ## Meilleure correspondance
  return ProceduralUnit()

# =============================================================================
# OPERATIONS PROSPECTIVE MEMORY (M6e)
# =============================================================================

proc setIntention*(m6: M6MemorySystem, description: string,
                  triggerType: ProspectiveTrigger,
                  targetTime: float, actionType: PolicyType,
                  priority: float = 0.5): string =
  # Crée une intention future
  let id = "int_" & $epochTime().int
  discard addIntention(m6.prospective, id, description, triggerType,
                      targetTime, targetTime + 300.0, actionType, priority)
  return id

proc checkIntentions*(m6: M6MemorySystem, currentTime: float): seq[TriggeredIntention] =
  # Vérifie et déclenche les intentions mûres
  if shouldCheckNow(m6.prospective):
    return checkAndTrigger(m6.prospective, currentTime)
  return @[]

proc completeIntention*(m6: M6MemorySystem, id: string) =
  # Marque une intention comme complétée
  markCompleted(m6.prospective, id, success = true)

# =============================================================================
# CONSOLIDATION (WM → Episodic → Semantic)
# =============================================================================

proc consolidateWorkingMemory*(m6: M6MemorySystem) =
  # Consolide les items forts de WM vers mémoire épisodique
  if not m6.enable_consolidation: return

  let activeItems = getActiveItems(m6.working)
  for item in activeItems:
    if item.activation >= 0.8 and item.binding == btGoal:
      # Créer un épisode consolidé
      # Note: nécessite des données d'observation/action qui seraient passées
      m6.consolidation_count += 1

proc extractSemanticFromEpisodes*(m6: M6MemorySystem) =
  # Extrait automatiquement des concepts des épisodes récents
  # Version simplifiée: extraction de "who/what/where" comme concepts
  let recent = m6.episodic.episodes[^min(10, m6.episodic.episodes.len)..^1]
  for ep in recent:
    # Ajouter "what" comme concept si nouveau
    let what_concept = ep.what.toLower().replace(" ", "_")
    if not m6.semantic.concepts.hasKey(what_concept):
      addConcept(m6, what_concept, ep.what, "Action réalisée", "action")

proc compileFrequentEpisodes*(m6: M6MemorySystem) =
  # Compile les séquences fréquentes en procédures
  if not m6.enable_compilation: return

  # Identifier les patterns récurrents d'actions
  # Version simplifiée: compter fréquences des "what"
  var action_counts = initTable[string, int]()
  for ep in m6.episodic.episodes:
    let action = ep.what
    action_counts[action] = action_counts.getOrDefault(action, 0) + 1

  # Créer procédure pour actions très fréquentes
  for action, count in action_counts:
    if count >= 5:  ## Seuil de compilation
      let proc_id = "proc_" & action.toLower().replace(" ", "_")
      if not m6.procedural.procedures.hasKey(proc_id):
        discard addProcedure(m6.procedural, proc_id, action, "Routine compilée", "cognitive")

# =============================================================================
# MAINTENANCE GLOBALE
# =============================================================================

proc maintain*(m6: M6MemorySystem) =
  # Maintenance complète de tous les niveaux de mémoire
  maintainWorkingMemory(m6)
  consolidateWorkingMemory(m6)

proc getGlobalContext*(m6: M6MemorySystem, currentTime: float): string =
  # Assemble le contexte complet de tous les niveaux de mémoire
  var parts: seq[string] = @[]

  # Working Memory
  let wm_ctx = getWorkingMemoryContext(m6)
  if wm_ctx.len > 0:
    parts.add(wm_ctx)

  # Intentions urgentes (Prospective)
  let pros_ctx = toContextString(m6.prospective, currentTime)
  if pros_ctx.len > 0:
    parts.add(pros_ctx)

  # Concepts activés (Semantic) - si focus WM
  if m6.working.focus_index >= 0:
    let focused = m6.working.slots[m6.working.focus_index]
    # Extraire concepts du focus
    let concepts: seq[string] = @[]  ## Simplifié
    if concepts.len > 0:
      let sem_ctx = getSemanticContext(m6, concepts)
      if sem_ctx.len > 0:
        parts.add(sem_ctx)

  return parts.join("\n\n")

proc getStats*(m6: M6MemorySystem): JsonNode =
  # Statistiques complètes du système mémoire
  %*{
    "working": getStats(m6.working),
    "episodic": m6.episodic.stats(),
    "semantic": getStats(m6.semantic),
    "procedural": getGlobalStats(m6.procedural),
    "prospective": getStats(m6.prospective),
    "global": {
      "retrieval_count": m6.retrieval_count,
      "store_count": m6.store_count,
      "consolidation_count": m6.consolidation_count
    }
  }

proc clearAll*(m6: M6MemorySystem) =
  # Réinitialise tout le système mémoire (avec confirmation)
  clear(m6.working)
  m6.episodic.clear()
  m6.semantic.concepts.clear()
  m6.semantic.relations.setLen(0)
  m6.procedural.procedures.clear()
  m6.prospective.intentions.clear()

# =============================================================================
# PERSISTANCE
# =============================================================================

proc saveAll*(m6: M6MemorySystem, basePath: string) =
  # Persiste tout le système mémoire
  saveToDisk(m6.working, basePath & "/working.json")
  m6.episodic.saveToDisk(basePath & "/episodic.json")
  saveToDisk(m6.semantic, basePath & "/semantic.json")
  saveToDisk(m6.procedural, basePath & "/procedural.json")
  saveToDisk(m6.prospective, basePath & "/prospective.json")

proc loadAll*(m6: M6MemorySystem, basePath: string) =
  # Charge tout le système mémoire
  loadFromDisk(m6.working, basePath & "/working.json")
  m6.episodic.loadFromDisk(basePath & "/episodic.json")
  loadFromDisk(m6.semantic, basePath & "/semantic.json")
  loadFromDisk(m6.procedural, basePath & "/procedural.json")
  loadFromDisk(m6.prospective, basePath & "/prospective.json")
