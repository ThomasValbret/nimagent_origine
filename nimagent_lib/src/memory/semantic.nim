## M6c - Semantic Memory (Mémoire Sémantique)
## ========================================
##
# Faits, concepts, relations sous forme de graphe
# Spread activation pour "association d'idées"
# Intégration M16 Semantic Pointers obligatoire
##

import std/[tables, times, json, math, algorithm, strutils, os]
import ../utils/async_compat
import ../cognitive_harness/m16_semantic_pointers
import ../providers/retrieval
import ./vector_store

type
  ConceptNode* = object
    # Noeud dans le graphe sémantique
    id*: string
    label*: string
    definition*: string
    category*: string              ## Taxonomie (ex: "animal", "outil")
    properties*: Table[string, string]
    activation_level*: float        ## Fréquence d'accès (0-1)
    last_accessed*: float

  SemanticRelation* = object
    # Relation entre concepts
    source_id*: string
    relation_type*: string        ## "is_a", "part_of", "causes", "associated"
    target_id*: string
    strength*: float                ## Force de la relation (0-1)

  SpreadActivationResult* = object
    # Résultat d'une propagation d'activation
    activated_concepts*: seq[tuple[id: string, level: float]]
    depth_reached*: int
    time_ms*: float

  SemanticMemory* = ref object
    # Memoire sémantique type "graphe de connaissances"
    concepts*: Table[string, ConceptNode]
    relations*: seq[SemanticRelation]

    # Indexation pour recherche rapide
    by_category*: Table[string, seq[string]]
    by_relation*: Table[string, seq[SemanticRelation]]

    ## M16 Integration
    symbol_table*: SymbolTable      ## Table de symboles pour encodage
    concept_vectors*: Table[string, SemanticPointer]

    ## Retrieval vectoriel (optionnel, modifiable a posteriori)
    retrievalEngine*: EmbeddingProvider
    vectorStore*: InMemoryVectorStore

    # Configuration
    spread_decay*: float            ## Décroissance propagation
    spread_threshold*: float        ## Seuil arrêt propagation
    minQueryLength*: int            ## Seuil caractères avant déclenchement vectoriel

proc newSemanticMemory*(vectorDim: int = 512): SemanticMemory =
  # Crée une nouvelle mémoire sémantique
  SemanticMemory(
    concepts: initTable[string, ConceptNode](),
    relations: @[],
    by_category: initTable[string, seq[string]](),
    by_relation: initTable[string, seq[SemanticRelation]](),
    symbol_table: initSymbolTable(vectorDim),
    concept_vectors: initTable[string, SemanticPointer](),
    vectorStore: newInMemoryVectorStore(),
    spread_decay: 0.3,
    spread_threshold: 0.1,
    minQueryLength: 3
  )

proc addConcept*(sm: SemanticMemory, id, label, definition, category: string) =
  # Ajoute un conceptNode au graphe sémantique
  let now = epochTime()

  var conceptNode = ConceptNode(
    id: id,
    label: label,
    definition: definition,
    category: category,
    properties: initTable[string, string](),
    activation_level: 0.5,
    last_accessed: now
  )

  sm.concepts[id] = conceptNode

  # Indexation par catégorie
  if not sm.by_category.hasKey(category):
    sm.by_category[category] = @[]
  sm.by_category[category].add(id)

  # Creation du pointeur sémantique M16
  let conceptVec = sm.symbol_table.encodeConcept(id, label, category)
  sm.concept_vectors[id] = conceptVec
  # Indexation vectorielle (M16 HRR comme embedding local)
  sm.vectorStore.add(Document(
    id: id,
    content: label & ": " & definition,
    metadata: category,
    category: category,
    embedding: conceptVec.vector.data,
    timestamp: now
  ))

proc addRelation*(sm: SemanticMemory, sourceId, relationType, targetId: string, strength: float = 0.5) =
  # Ajoute une relation entre deux concepts
  let rel = SemanticRelation(
    source_id: sourceId,
    relation_type: relationType,
    target_id: targetId,
    strength: strength
  )
  sm.relations.add(rel)

  # Indexation par source
  if not sm.by_relation.hasKey(sourceId):
    sm.by_relation[sourceId] = @[]
  sm.by_relation[sourceId].add(rel)

proc getConcept*(sm: SemanticMemory, id: string): ConceptNode =
  # Récupère un conceptNode par ID
  if sm.concepts.hasKey(id):
    result = sm.concepts[id]
    # Augmente activation
    sm.concepts[id].activation_level = min(1.0, result.activation_level + 0.1)
    sm.concepts[id].last_accessed = epochTime()
  else:
    result = default(ConceptNode)

proc getRelated*(sm: SemanticMemory, conceptId: string, relationType: string = ""): seq[SemanticRelation] =
  # Récupère les relations d'un conceptNode
  result = @[]
  if sm.by_relation.hasKey(conceptId):
    for rel in sm.by_relation[conceptId]:
      if relationType == "" or rel.relation_type == relationType:
        result.add(rel)

proc getByCategory*(sm: SemanticMemory, category: string): seq[ConceptNode] =
  # Récupère tous les concepts d'une catégorie
  result = @[]
  if sm.by_category.hasKey(category):
    for id in sm.by_category[category]:
      if sm.concepts.hasKey(id):
        result.add(sm.concepts[id])

proc cosineSimilarity(a, b: seq[float]): float =
  # Similarité cosinus entre deux vecteurs
  if a.len == 0 or b.len == 0 or a.len != b.len: return 0.0
  var dot, normA, normB = 0.0
  for i in 0..<a.len:
    dot += a[i] * b[i]
    normA += a[i] * a[i]
    normB += b[i] * b[i]
  if normA == 0.0 or normB == 0.0: return 0.0
  return dot / (sqrt(normA) * sqrt(normB))

proc setRetrievalEngine*(sm: SemanticMemory, engine: EmbeddingProvider) =
  ## Modifie le moteur de retrieval a posteriori.
  sm.retrievalEngine = engine

proc retrieveBySimilarity*(sm: SemanticMemory, query: string, topK: int = 3): seq[tuple[conceptNode: ConceptNode, score: float]] =
  ## Recherche sémantique synchrone: HRR local + vectorStore local.
  ## Zero appel reseau, deterministe, compatible avec tous les appelants existants.
  result = @[]

  # Si le vectorStore local est peuplé, on l'utilise (plus rapide que HRR brute-force)
  if sm.vectorStore.count() > 0:
    let queryVec = sm.symbol_table.encodeConcept("query", query, "query")
    let docs = sm.vectorStore.search(queryVec.vector.data, topK)
    for doc in docs:
      if sm.concepts.hasKey(doc.id):
        result.add((sm.concepts[doc.id], 1.0))
    if result.len > 0:
      return

  # Fallback HRR local (deterministe, pas d'appel reseau)
  let queryVec = sm.symbol_table.encodeConcept("query", query, "query")
  var scored: seq[tuple[score: float, conceptNode: ConceptNode]] = @[]
  for id, conceptNode in sm.concepts:
    if sm.concept_vectors.hasKey(id):
      let sim = cosineSimilarity(queryVec.vector.data, sm.concept_vectors[id].vector.data)
      if sim > 0.2:
        scored.add((sim, conceptNode))
  scored.sort(proc (a, b: auto): int = cmp(b.score, a.score))
  for i in 0..<min(topK, scored.len):
    result.add((scored[i].conceptNode, scored[i].score))

proc retrieveBySimilarityAsync*(sm: SemanticMemory, query: string, topK: int = 3): Future[seq[tuple[conceptNode: ConceptNode, score: float]]] {.async.} =
  ## Recherche sémantique asynchrone: retrievalEngine LLM si disponible et query riche,
  ## sinon fallback immediat sur la version synchrone HRR local.
  result = @[]

  if query.len >= sm.minQueryLength and sm.retrievalEngine != nil and sm.retrievalEngine.alive:
    let res = await sm.retrievalEngine.search(query, topK)
    if res.documents.len > 0 and not res.fallbackUsed:
      for doc in res.documents:
        if sm.concepts.hasKey(doc.id):
          result.add((sm.concepts[doc.id], 1.0))
      return

  # Fallback synchrone (zero-blocage)
  result = sm.retrieveBySimilarity(query, topK)

proc spreadActivation*(sm: SemanticMemory, startConceptId: string,
                       maxDepth: int = 3): SpreadActivationResult =
  # Propagation d'activation dans le graphe sémantique
  # Simule "association d'idées"
  let startTime = epochTime()

  var activated = initTable[string, float]()
  var currentWave = @[startConceptId]
  activated[startConceptId] = 1.0

  for depth in 1..maxDepth:
    var nextWave: seq[string] = @[]

    for conceptId in currentWave:
      let currentLevel = activated[conceptId]
      let relations = getRelated(sm, conceptId)

      for rel in relations:
        let spreadAmount = currentLevel * rel.strength * (1.0 - sm.spread_decay)

        if spreadAmount >= sm.spread_threshold:
          let targetId = rel.target_id
          if not activated.hasKey(targetId):
            activated[targetId] = 0.0
          activated[targetId] = max(activated[targetId], spreadAmount)
          nextWave.add(targetId)

    currentWave = nextWave
    if currentWave.len == 0:
      result.depth_reached = depth
      break

  # Conversion en résultat trié
  result.activated_concepts = @[]
  for id, level in activated:
    if id != startConceptId:  ## Exclure le conceptNode de départ
      result.activated_concepts.add((id, level))

  result.activated_concepts.sort(proc (a, b: auto): int = cmp(b.level, a.level))
  result.time_ms = (epochTime() - startTime) * 1000

proc getCommonAssociations*(sm: SemanticMemory, conceptId1, conceptId2: string,
                          maxDepth: int = 2): seq[tuple[conceptNode: ConceptNode, from1: float, from2: float]] =
  # Trouve les concepts activés par deux concepts (intersection)
  let spread1 = spreadActivation(sm, conceptId1, maxDepth)
  let spread2 = spreadActivation(sm, conceptId2, maxDepth)

  var from1Table = initTable[string, float]()
  for (id, level) in spread1.activated_concepts:
    from1Table[id] = level

  var from2Table = initTable[string, float]()
  for (id, level) in spread2.activated_concepts:
    from2Table[id] = level

  result = @[]
  for id, level1 in from1Table:
    if from2Table.hasKey(id) and sm.concepts.hasKey(id):
      result.add((sm.concepts[id], level1, from2Table[id]))

  # Tri par somme des activations
  result.sort(proc (a, b: auto): int =
    cmp(b.from1 + b.from2, a.from1 + a.from2)
  )

proc inferRelation*(sm: SemanticMemory, conceptId1, conceptId2: string): string =
  # Tente d'inférer une relation entre deux concepts via chemins indirects
  let common = getCommonAssociations(sm, conceptId1, conceptId2, maxDepth=3)

  if common.len == 0:
    return "aucune_relation_connue"

  # Analyse des chemins
  let bestBridge = common[0].conceptNode

  # Vérifie relations directes avec le pont
  var rel1 = ""
  var rel2 = ""

  for rel in getRelated(sm, conceptId1):
    if rel.target_id == bestBridge.id:
      rel1 = rel.relation_type
      break

  for rel in getRelated(sm, bestBridge.id):
    if rel.target_id == conceptId2:
      rel2 = rel.relation_type
      break

  if rel1 != "" and rel2 != "":
    return rel1 & "_via_" & bestBridge.label & "_" & rel2

  return "associé_via_" & bestBridge.label

proc toContext*(sm: SemanticMemory, activeConceptIds: seq[string]): string =
  # Génère contexte textuel pour LLM à partir des concepts actifs
  if activeConceptIds.len == 0:
    return ""

  var parts: seq[string] = @[]
  parts.add("[Connaissances pertinentes]:")

  for id in activeConceptIds:
    if sm.concepts.hasKey(id):
      let conceptNode = sm.concepts[id]
      parts.add("- " & conceptNode.label & ": " & conceptNode.definition)

      # Ajoute relations importantes
      let relations = getRelated(sm, id)
      if relations.len > 0:
        var relParts: seq[string] = @[]
        let upper = min(2, relations.len - 1)
        for rel in relations[0..upper]:
          if sm.concepts.hasKey(rel.target_id):
            relParts.add(rel.relation_type & " " & sm.concepts[rel.target_id].label)
        if relParts.len > 0:
          parts.add("  (" & relParts.join(", ") & ")")

  return parts.join("\n")

proc saveToDisk*(sm: SemanticMemory, filepath: string) =
  # Persiste la mémoire sémantique
  var conceptsJson = newJArray()
  for id, conceptNode in sm.concepts:
    var props = newJObject()
    for k, v in conceptNode.properties:
      props[k] = %v

    conceptsJson.add(%*{
      "id": conceptNode.id,
      "label": conceptNode.label,
      "definition": conceptNode.definition,
      "category": conceptNode.category,
      "properties": props,
      "activation_level": conceptNode.activation_level
    })

  var relationsJson = newJArray()
  for rel in sm.relations:
    relationsJson.add(%*{
      "source_id": rel.source_id,
      "relation_type": rel.relation_type,
      "target_id": rel.target_id,
      "strength": rel.strength
    })

  let data = %*{
    "concepts": conceptsJson,
    "relations": relationsJson
  }
  writeFile(filepath, data.pretty())

proc loadFromDisk*(sm: SemanticMemory, filepath: string) =
  # Charge la mémoire sémantique
  if not fileExists(filepath): return

  let data = parseFile(filepath)

  # Chargement concepts
  if data.hasKey("concepts"):
    for j in data["concepts"]:
      let id = j["id"].getStr()
      let label = j["label"].getStr()
      let definition = j["definition"].getStr()
      let category = j["category"].getStr()

      addConcept(sm, id, label, definition, category)

      # Propriétés
      if j.hasKey("properties"):
        for k, v in j["properties"]:
          sm.concepts[id].properties[k] = v.getStr()

  # Chargement relations
  if data.hasKey("relations"):
    for j in data["relations"]:
      let source = j["source_id"].getStr()
      let relType = j["relation_type"].getStr()
      let target = j["target_id"].getStr()
      let strength = j["strength"].getFloat()
      addRelation(sm, source, relType, target, strength)

proc getStats*(sm: SemanticMemory): JsonNode =
  # Statistiques de la mémoire sémantique
  var categories = newJObject()
  for cat, ids in sm.by_category:
    categories[cat] = %ids.len

  %*{
    "concept_count": sm.concepts.len,
    "relation_count": sm.relations.len,
    "categories": categories,
    "vector_dim": sm.symbol_table.dim
  }
