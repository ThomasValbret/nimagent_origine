#
## M16: Couche de Pointeurs Sémantiques (SPA)
## ===========================================
##
## Implémentation de la Semantic Pointer Architecture (Eliasmith, 2013)
## Basée sur les Holographic Reduced Representations (Plate, 1995)
##
## Cette couche s'installe AU-DESSUS du harnais M1-M7.
## Elle encode les épisodes M6 et les variables V1-V5 en structures vectorielles
## manipulables via opérations algébriques (binding, superposition).
##
## Architecture:
##   Harnais M1-M7 → M16(SPA) → Structures cognitives haut niveau
##                        ↓
##                 Pointeurs sémantiques
##

import std/[math, random, tables, hashes, algorithm, json]
import harness_types

type
  ## Dimension des vecteurs sémantiques (hyperdimensionnel)
  ## 512 dimensions = bon compromis capacité/bruit
  SemanticDimension* = range[512..2048]

  ## Vecteur sémantique de base
  SemanticVector* = object
    ## Représentation distribuée fixe-dimension
    data*: seq[float]
    dim*: int
    normalized*: bool

  ## Types de structures encodables
  SemanticStructure* = enum
    ssConcept        ## Concept atomique (chat, action)
    ssRelation       ## Relation binaire (agent-action, objet-lieu)
    ssEpisode        ## Épisode complet (who/what/where/when/valence)
    ssRule           ## Règle condition-action
    ssSequence       ## Séquence temporelle
    ssHierarchy      ## Hiérarchie (arbres)

  ## Pointeur sémantique typé
  SemanticPointer* = object
    ## "Pointeur" vers contenu sémantique
    vector*: SemanticVector
    ptype*: SemanticStructure
    depth*: int           ## Profondeur de binding (pour débogage)
    source*: string       ## Origine (ex: "M6_episodic", "V1_precision")

  ## Dictionnaire de symboles de base
  SymbolTable* = object
    ## Table des symboles atomiques (vecteurs de base)
    symbols*: Table[string, SemanticVector]
    dim*: int

  ## M16: Module Pointeurs Sémantiques
  SemanticPointerM16* = object
    ## Couche cognitive supérieure
    enabled*: bool
    symbol_table*: SymbolTable
    dim*: int

    # Récepteurs du harnais
    last_episode*: SemanticPointer    ## Dernier épisode encodé
    current_state*: SemanticPointer    ## État cognitif courant
    context_stack*: seq[SemanticPointer] ## Pile contextuelle

    # Bindings récents (pour cleanup/unbind)
    recent_bindings*: seq[tuple[a, b, result: SemanticVector]]

  ## Résultat de factorisation (décodage)
  FactorizationResult* = object
    ## Résultat de la décomposition d'un pointeur
    success*: bool
    candidates*: seq[tuple[symbol: string, similarity: float]]
    best_match*: string
    confidence*: float

# ═══════════════════════════════════════════════════════════════════════════════
# OPÉRATIONS VECTORIELLES DE BASE (Plate, 1995)
# ═══════════════════════════════════════════════════════════════════════════════

proc generateRandomVector*(dim: int): SemanticVector =
  ## Génère vecteur aléatoire normalisé (distribution normale)
  result.dim = dim
  result.data = newSeq[float](dim)
  var sum_sq = 0.0

  for i in 0..<dim:
    let v = gauss(0.0, 1.0)  ## N(0,1)
    result.data[i] = v
    sum_sq += v * v

  ## Normalisation
  let norm = sqrt(sum_sq / dim.float)
  if norm > 0:
    for i in 0..<dim:
      result.data[i] /= norm
  result.normalized = true

proc circularConvolve*(a, b: SemanticVector): SemanticVector =
  ## Binding: ⊛ (circular convolution)
  ## Formule: u_i = Σ_j a_j * b_{(i-j) mod D}
  ##
  ## Cette opération BIND deux vecteurs en un nouveau vecteur
  ## dissimilaire aux entrées, de même dimension.
  assert a.dim == b.dim, "Dimension mismatch"

  result.dim = a.dim
  result.data = newSeq[float](a.dim)

  for i in 0..<a.dim:
    var sum = 0.0
    for j in 0..<a.dim:
      let idx = (i - j) mod a.dim
      if idx < 0: continue  ## Safety
      sum += a.data[j] * b.data[idx]
    result.data[i] = sum / a.dim.float  ## Normalisation

  result.normalized = false

proc involution*(v: SemanticVector): SemanticVector =
  ## Inverse approximatif (unbinding preparation)
  ## w^+ = (w_1, w_D, w_{D-1}, ..., w_2)
  result.dim = v.dim
  result.data = newSeq[float](v.dim)

  result.data[0] = v.data[0]
  for i in 1..<v.dim:
    result.data[i] = v.data[v.dim - i]

  result.normalized = v.normalized

proc unbind*(bound, binder: SemanticVector): SemanticVector =
  ## Unbinding: bound ⊛ binder^+
  ## Récupère approximativement le vecteur lié
  let inv = involution(binder)
  result = circularConvolve(bound, inv)

proc superpose*(vectors: openArray[SemanticVector]): SemanticVector =
  ## Superposition: + (addition)
  ## Union-like operation, vecteurs restent identifiables
  assert vectors.len > 0, "Empty superposition"

  let dim = vectors[0].dim
  result.dim = dim
  result.data = newSeq[float](dim)

  for v in vectors:
    assert v.dim == dim
    for i in 0..<dim:
      result.data[i] += v.data[i]

  ## Normalisation
  var norm = 0.0
  for v in result.data:
    norm += v * v
  norm = sqrt(norm / dim.float)
  if norm > 0:
    for i in 0..<dim:
      result.data[i] /= norm
  result.normalized = true

proc dot*(a, b: SemanticVector): float =
  ## Similarité cosinus (produit scalaire)
  ## Deux vecteurs similaires → dot ≈ 1.0
  ## Deux vecteurs aléatoires → dot ≈ 0.0
  assert a.dim == b.dim
  var sum = 0.0
  for i in 0..<a.dim:
    sum += a.data[i] * b.data[i]
  result = sum / a.dim.float

proc cleanup*(v: SemanticVector, symbols: SymbolTable): FactorizationResult =
  ## Cleanup memory: trouve le symbole le plus proche
  ## Résout le "factorization problem" via recherche exhaustive
  result.candidates = @[]
  var best_sim = -1.0

  for name, candidate in symbols.symbols:
    let sim = dot(v, candidate)
    result.candidates.add((name, sim))

    if sim > best_sim:
      best_sim = sim
      result.best_match = name
      result.confidence = sim

  algorithm.sort(result.candidates, proc (a, b: auto): int =
    cmp(b.similarity, a.similarity), Descending)

  result.success = best_sim > 0.3  ## Seuil de reconnaissance

# ═══════════════════════════════════════════════════════════════════════════════
# TABLE DE SYMBOLES
# ═══════════════════════════════════════════════════════════════════════════════

proc initSymbolTable*(dim: int = 512): SymbolTable =
  ## Initialise table de symboles atomiques
  randomize()
  result.dim = dim
  result.symbols = initTable[string, SemanticVector]()

proc registerSymbol*(table: var SymbolTable, name: string) =
  ## Enregistre nouveau symbole atomique
  if not table.symbols.hasKey(name):
    table.symbols[name] = generateRandomVector(table.dim)

proc getSymbol*(table: SymbolTable, name: string): SemanticVector =
  ## Récupère vecteur d'un symbole
  if table.symbols.hasKey(name):
    result = table.symbols[name]
  else:
    result = generateRandomVector(table.dim)

proc getOrCreate*(table: var SymbolTable, name: string): SemanticVector =
  ## Récupère ou crée symbole
  registerSymbol(table, name)
  result = table.symbols[name]

proc encodeConcept*(table: var SymbolTable, id, label, category: string): SemanticPointer =
  ## Encode un concept avec ses proprietes
  ## Combine id + label + category en pointeur semantique
  let idVec = getOrCreate(table, id)
  let labelVec = getOrCreate(table, label)
  let catVec = getOrCreate(table, category)

  ## Superposition: ID + LABEL + CATEGORY
  var combined = circularConvolve(idVec, labelVec)
  combined = circularConvolve(combined, catVec)

  result = SemanticPointer(
    vector: combined,
    ptype: ssConcept,
    depth: 2,
    source: "semantic_memory"
  )

# ═══════════════════════════════════════════════════════════════════════════════
# ENCODEURS STRUCTURELS
# ═══════════════════════════════════════════════════════════════════════════════

proc encodeRoleFiller*(table: var SymbolTable,
                       role: string,
                       filler: string): SemanticPointer =
  ## Encode relation role-filler: ROLE ⊛ FILLER
  ## Exemple: "AGENT" ⊛ "John", "ACTION" ⊛ "mange"
  let role_vec = table.getOrCreate(role)
  let filler_vec = table.getOrCreate(filler)
  let bound = circularConvolve(role_vec, filler_vec)

  result = SemanticPointer(
    vector: bound,
    ptype: ssRelation,
    depth: 1,
    source: "role_filler_" & role & "_" & filler
  )

proc encodeEpisode*(m16: var SemanticPointerM16,
                    who, what, where: string,
                    valence: float): SemanticPointer =
  ## Encode épisode complet avec structure (who/what/where/valence)
  ## Episode = WHO⊛who + WHAT⊛what + WHERE⊛where + VALENCE⊛valence_vec

  let who_ptr = encodeRoleFiller(m16.symbol_table, "WHO", who)
  let what_ptr = encodeRoleFiller(m16.symbol_table, "WHAT", what)
  let where_ptr = encodeRoleFiller(m16.symbol_table, "WHERE", where)

  ## Valence comme vecteur directionnel (positif/négatif)
  let valence_name = if valence > 0: "POSITIVE" else: "NEGATIVE"
  let valence_ptr = encodeRoleFiller(m16.symbol_table, "VALENCE", valence_name)

  ## Superposition de tous les bindings
  let components = @[who_ptr.vector, what_ptr.vector, where_ptr.vector, valence_ptr.vector]
  let episode_vec = superpose(components)

  result = SemanticPointer(
    vector: episode_vec,
    ptype: ssEpisode,
    depth: 2,
    source: "M6_episodic"
  )

  m16.last_episode = result

proc encodeRule*(table: var SymbolTable,
                 condition, action: string): SemanticPointer =
  ## Encode règle: IF condition THEN action
  ## Règle = CONDITION⊛cond + ACTION⊛act

  let cond_ptr = encodeRoleFiller(table, "CONDITION", condition)
  let act_ptr = encodeRoleFiller(table, "ACTION", action)
  let rule_vec = superpose(@[cond_ptr.vector, act_ptr.vector])

  result = SemanticPointer(
    vector: rule_vec,
    ptype: ssRule,
    depth: 2,
    source: "rule_" & condition & "_" & action
  )

proc encodeSequence*(table: var SymbolTable,
                     items: openArray[string]): SemanticPointer =
  ## Encode séquence: item1 ; item2 ; item3
  ## Utilise marqueurs positionnels: POS1⊛item1 + POS2⊛item2 + ...

  var components: seq[SemanticVector] = @[]
  for i, item in items:
    let pos_marker = "POS" & $i
    let item_ptr = encodeRoleFiller(table, pos_marker, item)
    components.add(item_ptr.vector)

  let seq_vec = superpose(components)

  result = SemanticPointer(
    vector: seq_vec,
    ptype: ssSequence,
    depth: 2,
    source: "sequence_" & $items.len
  )

# ═══════════════════════════════════════════════════════════════════════════════
# DÉCODEURS (QUERY)
# ═══════════════════════════════════════════════════════════════════════════════

proc queryEpisode*(episode: SemanticPointer,
                   table: SymbolTable,
                   role: string): FactorizationResult =
  ## Interroge épisode: "Qui?" → unbind(episode, WHO)
  ## Formule: episode ⊛ WHO^+ ≈ who

  let role_vec = table.getSymbol(role)
  let unbound = unbind(episode.vector, role_vec)
  result = cleanup(unbound, table)

proc findSimilarEpisodes*(query: SemanticPointer,
                          episodes: openArray[SemanticPointer],
                          threshold: float = 0.5): seq[SemanticPointer] =
  ## Recherche épisodes similaires par similarité vectorielle
  result = @[]
  for ep in episodes:
    let sim = dot(query.vector, ep.vector)
    if sim > threshold:
      result.add(ep)

  algorithm.sort(result, proc (a, b: SemanticPointer): int =
    let sim_a = dot(query.vector, a.vector)
    let sim_b = dot(query.vector, b.vector)
    cmp(sim_b, sim_a), Descending)

proc decodeHierarchy*(root: SemanticPointer,
                      table: SymbolTable,
                      depth: int = 3): JsonNode =
  ## Décode structure hiérarchique récursivement
  ## Extrait CHILD, NEXT relations

  result = %*{}
  result["root_similarity"] = %cleanup(root.vector, table).best_match

  var children: seq[JsonNode] = @[]
  for i in 0..<depth:
    let child_query = queryEpisode(root, table, "CHILD" & $i)
    if child_query.success:
      children.add(%child_query.best_match)

  result["children"] = %children

# ═══════════════════════════════════════════════════════════════════════════════
# INTÉGRATION AVEC HARNET M1-M7
# ═══════════════════════════════════════════════════════════════════════════════

proc encodeStateVariables*(m16: var SemanticPointerM16,
                         vars: StateVariables): SemanticPointer =
  ## Encode variables V1-V5 en pointeur sémantique
  ## Utile pour comparaison d'états cognitifs

  let v1 = encodeRoleFiller(m16.symbol_table, "V1",
      if vars.v1_precision > 0.5: "CERTAIN" else: "UNCERTAIN")
  let v2 = encodeRoleFiller(m16.symbol_table, "V2",
      if vars.v2_arousal > 0.5: "ALERT" else: "RELAXED")
  let v3 = encodeRoleFiller(m16.symbol_table, "V3",
      if vars.v3_fatigue_level > 0.5: "TIRED" else: "FRESH")
  let v4 = encodeRoleFiller(m16.symbol_table, "V4",
      if vars.v4_threat_imminent: "THREAT" else: "SAFE")
  let v5 = encodeRoleFiller(m16.symbol_table, "V5",
      if vars.v5_urgency > 0.5: "URGENT" else: "CASUAL")

  let state_vec = superpose(@[v1.vector, v2.vector, v3.vector, v4.vector, v5.vector])

  result = SemanticPointer(
    vector: state_vec,
    ptype: ssConcept,
    depth: 1,
    source: "V1V5_state"
  )

  m16.current_state = result

proc compareStates*(s1, s2: SemanticPointer): float =
  ## Compare deux états cognitifs (0.0 = différent, 1.0 = identique)
  result = dot(s1.vector, s2.vector)

proc predictNextState*(m16: SemanticPointerM16,
                       current: SemanticPointer,
                       transition_rule: SemanticPointer): SemanticPointer =
  ## Prédit état suivant via application règle
  ## Utilise binding: current ⊛ rule

  let predicted = circularConvolve(current.vector, transition_rule.vector)
  result = SemanticPointer(
    vector: predicted,
    ptype: ssConcept,
    depth: current.depth + 1,
    source: "predicted_state"
  )

# ═══════════════════════════════════════════════════════════════════════════════
# CONSTRUCTEUR M16
# ═══════════════════════════════════════════════════════════════════════════════

proc initSemanticPointerM16*(dim: int = 512,
                             enabled: bool = true): SemanticPointerM16 =
  ## Initialise couche M16
  result.enabled = enabled
  result.dim = dim
  result.symbol_table = initSymbolTable(dim)
  result.context_stack = @[]
  result.recent_bindings = @[]

  ## Enregistre symboles de base
  registerSymbol(result.symbol_table, "AGENT")
  registerSymbol(result.symbol_table, "ACTION")
  registerSymbol(result.symbol_table, "OBJECT")
  registerSymbol(result.symbol_table, "LOCATION")
  registerSymbol(result.symbol_table, "TIME")
  registerSymbol(result.symbol_table, "WHO")
  registerSymbol(result.symbol_table, "WHAT")
  registerSymbol(result.symbol_table, "WHERE")
  registerSymbol(result.symbol_table, "WHEN")
  registerSymbol(result.symbol_table, "VALENCE")
  registerSymbol(result.symbol_table, "POSITIVE")
  registerSymbol(result.symbol_table, "NEGATIVE")
  registerSymbol(result.symbol_table, "CONDITION")
  registerSymbol(result.symbol_table, "RESULT")

proc getStats*(m16: SemanticPointerM16): JsonNode =
  ## Statistiques du module M16
  result = %*{
    "enabled": m16.enabled,
    "dimension": m16.dim,
    "symbols_registered": m16.symbol_table.symbols.len,
    "context_depth": m16.context_stack.len,
    "last_episode_source": m16.last_episode.source
  }

proc saveSymbols*(m16: SemanticPointerM16, filepath: string) =
  ## Sauvegarde le dictionnaire de vecteurs sémantiques (très important pour ne pas changer d'espace vectoriel)
  var j = newJObject()
  for name, vec in m16.symbol_table.symbols:
    var arr = newJArray()
    for v in vec.data: arr.add(%v)
    j[name] = %*{"dim": vec.dim, "normalized": vec.normalized, "data": arr}
  let finalJson = %*{"dim": m16.dim, "symbols": j}
  writeFile(filepath, $finalJson)

proc loadSymbols*(m16: var SemanticPointerM16, filepath: string) =
  ## Charge le dictionnaire de vecteurs sémantiques
  try:
    let j = parseJson(readFile(filepath))
    m16.dim = j["dim"].getInt()
    m16.symbol_table.dim = m16.dim
    for name, node in j["symbols"]:
      var vec = SemanticVector(dim: node["dim"].getInt(), normalized: node["normalized"].getBool(), data: @[])
      for v in node["data"]: vec.data.add(v.getFloat())
      m16.symbol_table.symbols[name] = vec
  except CatchableError as e:
    echo "[Harness M16] Génération d'un nouveau dictionnaire de vecteurs (" & e.msg & ")"
