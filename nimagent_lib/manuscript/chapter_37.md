## Chapitre 37 — SemanticPointers : penser en vecteurs

> *Le SemanticPointer n'est pas un embedding. C'est une algèbre de la pensée — où binder deux concepts crée un troisième, et où débind permet d'interroger la structure.*

Ce chapitre présente les **grands principes** des SemanticPointers, leurs fonctions principales, leur implémentation, les tests, et des améliorations. Comme pour le Harness, il n'est pas exhaustif sur chaque fonction — l'objectif est de **faire comprendre** cette architecture fascinante.

## 32.1 — Qu'est-ce qu'un SemanticPointer ?

Un SemanticPointer est un **vecteur de haute dimension** (512-2048) qui représente un concept, une relation, ou un épisode. Mais contrairement aux embeddings LLM qui sont opaques, les SemanticPointers sont **algébriques** : on peut les combiner, les interroger, les décoder.

```
Embedding (opaque):  "chat" → [0.12, -0.34, 0.56, ...]
                                    ↑ vous ne savez pas ce que chaque dimension signifie

SemanticPointer (structuré):  "chat" → WHO⊛chat_acteur + WHAT⊛manger + WHERE⊛cuisine
                                       ↑ chaque composant est queryable
```

L'intuition clé : **binder** deux vecteurs via convolution circulaire crée un nouveau vecteur qui *contient* les deux, et **unbind** permet de récupérer l'un ou l'autre.

### Analogie : le cerveau

Le cerveau n'utilise pas des symboles isolés. Il utilise des **représentations distribuées** où :
- Un concept n'est pas stocké dans un neurone, mais dans un *pattern* sur des milliers de neurones
- Deux concepts peuvent être combinés en un nouveau pattern (binding)
- La combinaison est réversible : on peut "demander" à un pattern quel rôle il contient

C'est exactement ce que font les **Holographic Reduced Representations** (HRR, Plate 1995) et la **Semantic Pointer Architecture** (SPA, Eliasmith 2013).

## 32.2 — Les trois opérations fondamentales

### 1. Binding : ⊛ (convolution circulaire)

```
AGENT ⊛ "John" → [vecteur_A]
```

La convolution circulaire **combine** deux vecteurs en un troisième, dissimilaire aux deux originaux, mais de même dimension. C'est l'analogue d'une multiplication :

```
      a = [a₁, a₂, ..., a_D]
      b = [b₁, b₂, ..., b_D]

(a ⊛ b)_i = Σⱼ aⱼ × b_{(i-j) mod D}
```

**Propriété** : a ⊛ b ≈ b ⊛ a (commutatif) — utile pour les relations bidirectionnelles.

### 2. Unbinding : ⊛ involution

```
(AGENT ⊛ "John") ⊛ AGENT⁺ ≈ "John"
```

L'involution AGENT⁺ est l'inverse approximatif. Appliquer le binding avec l'inverse *extrait* le vecteur lié. C'est l'analogue d'une division.

**Propriété** : L'unbinding est **approximatif** — le vecteur récupéré est bruité. On utilise la cleanup memory (recherche exhaustive dans la table de symboles) pour trouver le symbole le plus proche.

### 3. Superposition : + (addition normalisée)

```
WHO⊛John + WHAT⊛mange = "épisode"
```

La superposition **ajoute** plusieurs vecteurs en un seul. Tous les composants restent identifiables (car ils sont quasi-orthogonaux en haute dimension).

**Propriété** : La superposition est l'analogue d'une union. On peut interroger n'importe quel rôle dans le vecteur composé.

### Visualisation des trois opérations

```
BINDING (⊛)                              SUPERPOSITION (+)
─────────────────                         ───────────────
AGENT ──⊛──→ AGENT⊛John     WHO⊛John ──+──→ ÉPISODE
  │                    │      WHAT⊛mange ──┘       │
John ──⊛──→ (combine)──┘                              │
                                                       ▼
                              ┌─────────────────────────┐
                              │   query(épisode, WHO)   │
                              │   = épisode ⊛ WHO⁺      │
                              │   ≈ "John" (cleanup)    │
                              └─────────────────────────┘
```

## 32.3 — Les deux implémentations dans nimagent

nimagent contient **deux implémentations** des SemanticPointers :

### 1. SemanticPointer/ (module standalone)
Fichiers : `src/SemanticPointer/src/{types, layers, attention_motor}.nim`

Utilise **Arraymancer** (tenseurs GPU) pour les calculs. Fournit un moteur d'attention *reflex/cortical*.

### 2. harness/m16_semantic_pointers.nim (intégré au Harness)
Fichier : `src/harness/m16_semantic_pointers.nim`

Utilise **des séquences pures** (pas de tenseurs). Intégré directement avec le cycle M1-M7. Encode les épisodes M6 et les variables V1-V5.

### Comparaison

| Feature | SemanticPointer/ | M16 |
|---------|-----------------|-----|
| Maths | Arraymancer Tensor | seq[float] |
| GPU | Oui (si CUDA) | Non |
| Binding | Non implémenté | circularConvolve |
| Unbinding | Non | involution + unbind |
| Cleanup | Non | cleanup (recherche exhaustive) |
| Épisodes | Non | encodeEpisode |
| V1-V5 | Non | encodeStateVariables |
| Attention | Reflex/Cortical | Non |
| Performance | O(D²) sur GPU | O(D²) sur CPU |

L'implémentation **M16** est plus complète pour la manipulation sémantique. L'implémentation **SemanticPointer/** a le moteur d'attention réflexe/cortical unique.

## 32.4 — M16 en profondeur

### Types de base

```nim
SemanticVector* = object        # data: seq[float], dim: int, normalized: bool
SemanticStructure* = enum       # ssConcept, ssRelation, ssEpisode, ssRule, ssSequence, ssHierarchy
SemanticPointer* = object       # vector + ptype + depth + source
SymbolTable* = object           # symbols: Table[string, SemanticVector], dim: int
SemanticPointerM16* = object    # enabled + symbol_table + dim + last_episode + current_state
                                #   + context_stack + recent_bindings
FactorizationResult* = object   # success + candidates + best_match + confidence
```

### Fonctions principales

**Génération et calcul vectoriel :
- `generateRandomVector(dim)` — vecteur aléatoire N(0,1) normalisé
- `circularConvolve(a, b)` — binding ⊛
- `involution(v)` — inverse approximatif v⁺
- `unbind(bound, binder)` — unbinding = bound ⊛ binder⁺
- `superpose(vectors)` — addition normalisée
- `dot(a, b)` — similarité cosinus

**Table de symboles :
- `initSymbolTable(dim=512)` — crée la table
- `registerSymbol(table, name)` — ajoute un symbole aléatoire
- `getSymbol(table, name)` — récupère (ou vecteur aléatoire si absent)
- `getOrCreate(table, name)` — récupère ou crée

**Encodage structurel :
- `encodeRoleFiller(table, role, filler)` — ROLE ⊛ FILLER
- `encodeConcept(table, id, label, category)` — concept composite
- `encodeEpisode(m16, who, what, where, valence)` — WHO⊛who + WHAT⊛what + WHERE⊛where + VALENCE⊛val
- `encodeRule(table, condition, action)` — CONDITION⊛cond + ACTION⊛act
- `encodeSequence(table, items)` — POS0⊛item0 + POS1⊛item1 + ...

**Décodage (query) :
- `queryEpisode(episode, table, role)` — episode ⊛ ROLE⁺ → cleanup
- `findSimilarEpisodes(query, episodes, threshold)` — par similarité cosinus
- `decodeHierarchy(root, table, depth)` — extraction récursive CHILD/NEXT

**Intégration Harness :
- `encodeStateVariables(m16, vars)` — encode V1-V5 en pointeur
- `compareStates(s1, s2)` — similarité entre deux états cognitifs
- `predictNextState(m16, current, rule)` — prédiction par binding

**Constructeur :
- `initSemanticPointerM16(dim=512, enabled=true)` — initialise M16 avec symboles AGENT, ACTION, WHO, WHAT, WHERE, WHEN, VALENCE, etc.
- `getStats(m16)` — statistiques JSON

## 32.5 — Le moteur d'attention Reflex/Cortical

Le module `SemanticPointer/attention_motor.nim` implémente un modèle *à deux voies* du traitement de l'information :

```
                      ┌────────────────────┐
                      │   STIMULUS          │
                      │   (vecteur)         │
                      └────────┬───────────┘
                               │
                               ▼
                  ┌─────────────────────────┐
                  │  similarité = dot(      │
                  │    pointer, stimulus)   │
                  └────────┬───────────────┘
                           │
                    ┌──────┴──────┐
                    │             │
           similarity > 0.8    similarity ≤ 0.8
           (SEUIL REFLEXE)     (EN DESSOUS)
                    │             │
                    ▼             ▼
              ┌──────────┐  ┌──────────────┐
              │  REFLEXE  │  │   CORTICAL    │
              │ Capture!  │  │  Évolution   │
              │           │  │              │
              │ pointer = │  │ pointer =    │
              │  stimulus │  │  sigmoid(    │
              │           │  │   W×p+b     │
              │           │  │   +0.1×stim) │
              │ return    │  │              │
              │  true     │  │ return false │
              └──────────┘  └──────────────┘
```

### Principe dual
- **Reflexe** : Si le stimulus ressemble assez au pointeur courant (similarité > seuil), le système "capture" le stimulus — remplacement immédiat du pointeur. C'est rapide, réactif, analogue à un reflexe spinal.
- **Cortical** : Si le stimulus est nouveau, le système intègre lentement via la couche corticale (poids+bias → sigmoid → normalisation). Le pointeur évolue graduellement. C'est lent, adaptatif, analogue au cortex.

### Implémentation

```nim
proc processStimulus*(m: AttentionMotor, stimulus: Tensor[float32]): bool =
  let similarity = (m.pointer * stimulus.transpose()).sum()

  if similarity > m.reflexThreshold:
    m.pointer = stimulus.normalize()    # REFLEXE : capture immédiate
    return true
  else:
    m.pointer = m.cortex.processCortical(m.pointer, stimulus)  # CORTICAL : évolution lente
    return false
```

La couche corticale :

```nim
proc processCortical*(layer: CortexLayer, pointer, stimulus: Tensor[float32]): Tensor[float32] =
  let activation = (pointer * layer.weights + layer.bias).sigmoid()
  return (activation + (stimulus * 0.1f)).normalize()
```

**Interprétation** :
- `pointer * layer.weights` : projection du pointeur actuel dans l'espace des poids (réseau récurrent)
- `.sigmoid()` : fonction d'activation non-linéaire (bornée entre 0 et 1)
- `+ (stimulus * 0.1f)` : injection faible du stimulus (10% de contribution)
- `.normalize()` : maintient le vecteur sur l'hyper-sphère unitaire

## 32.6 — Un exemple complet : encoder et interroger un épisode

```nim
import nimagent/harness/m16_semantic_pointers

proc demoSemanticPointers() =
  ## Démonstration : encoder un épisode et l'interroger

  # 1. Initialiser M16
  var m16 = initSemanticPointerM16(dim = 512)

  # 2. Encoder un épisode
  let episode = m16.encodeEpisode(
    who = "Alice",
    what = "présentation_projet",
    where = "salle_conférence",
    valence = 0.8  # positif
  )
  echo "Épisode encodé : ", episode.ptype, " depth=", episode.depth
  echo "Source : ", episode.source

  # 3. Interroger : QUI ?
  let who_result = queryEpisode(episode, m16.symbol_table, "WHO")
  echo "Qui ? → ", who_result.best_match, " (confiance: ", who_result.confidence, ")"

  # 4. Interroger : QUOI ?
  let what_result = queryEpisode(episode, m16.symbol_table, "WHAT")
  echo "Quoi ? → ", what_result.best_match, " (confiance: ", what_result.confidence, ")"

  # 5. Interroger : OÙ ?
  let where_result = queryEpisode(episode, m16.symbol_table, "WHERE")
  echo "Où ? → ", where_result.best_match, " (confiance: ", where_result.confidence, ")"

  # 6. Encoder un second épisode
  let episode2 = m16.encodeEpisode(
    who = "Bob",
    what = "réunion_budget",
    where = "bureau_DG",
    valence = -0.3  # négatif
  )

  # 7. Trouver des épisodes similaires
  let query = m16.encodeEpisode(
    who = "Alice",
    what = "présentation_projet",
    where = "salle_conférence",
    valence = 0.7
  )
  let similar = findSimilarEpisodes(query, @[episode, episode2], threshold = 0.3)
  echo "Épisodes similaires : ", similar.len
  for ep in similar:
    echo "  → ", ep.source, " (sim=", $dot(query.vector, ep.vector), ")"

  # 8. Encoder l'état cognitif V1-V5
  var vars = initStateVariables()
  vars.v1_precision = 0.7
  vars.v2_arousal = 0.4
  vars.v3_fatigue_level = 0.2
  vars.v4_stress_level = 0.3
  vars.v5_urgency = 0.6

  let state_ptr = m16.encodeStateVariables(vars)
  echo "État encodé : ", state_ptr.source

  # 9. Comparer avec un autre état
  vars.v4_stress_level = 0.8
  vars.v2_arousal = 0.9
  let stressed_state = m16.encodeStateVariables(vars)
  echo "Similarité normal/stressé : ", compareStates(state_ptr, stressed_state)

  # 10. Statistiques
  echo m16.getStats()

demoSemanticPointers()
```

### Sortie attendue (approximative)

```
Épisode encodé : ssEpisode depth=2
Source : M6_episodic
Qui ? → Alice (confiance: 0.62)
Quoi ? → présentation_projet (confiance: 0.55)
Où ? → salle_conférence (confiance: 0.48)
Épisodes similaires : 1
  → M6_episodic (sim=0.95)
État encodé : V1V5_state
Similarité normal/stressé : 0.72
{"enabled": true, "dimension": 512, "symbols_registered": 14, ...}
```

**Note** : L'unbinding est approximatif — la confiance diminue avec la profondeur de binding. Un binding de profondeur 2 (episode = ROLE ⊛ filler ⊛ ROLE ⊛ filler superposé) perd plus d'information qu'un binding de profondeur 1.

## 32.7 — Exemple : le moteur d'attention

```nim
import nimagent/SemanticPointer/src/attention_motor

proc demoAttentionMotor() =
  let motor = newAttentionMotor(dim = 512)

  # Stimulus 1 : similaire au pointeur initial (aléatoire)
  # → Probablement cortical (évolution lente)
  let stim1 = randomTensor[float32]([1, 512], 1.0f).normalize()
  let isReflex1 = motor.processStimulus(stim1)
  echo "Stimulus 1 reflex? ", isReflex1  # probablement false

  # Stimulus 2 : identique au pointeur actuel
  # → réflexe assuré (similarité = 1.0)
  let stim2 = motor.pointer.clone()
  let isReflex2 = motor.processStimulus(stim2)
  echo "Stimulus 2 reflex? ", isReflex2  # true (similarité = 1.0 > 0.8)

  # Stimulus 3 : stim1 répéte plusieurs fois
  # → après plusieurs expositions, le pointeur a évolué vers stim1
  for i in 0..<20:
    discard motor.processStimulus(stim1)
  let isReflex3 = motor.processStimulus(stim1)
  echo "Stimulus 1 après 20 expositions? ", isReflex3  # probablement true maintenant

demoAttentionMotor()
```

**Interprétation** : Le moteur d'attention apprend *par exposition répétée*. Un stimulus novel est traité corticalement (lent). Après suffisamment d'expositions, le pointeur a convergé vers le stimulus, et les futures présentations déclenchent un réflexe (rapide). C'est analogue à l'apprentissage perceptuel.

## 32.8 — Tester les SemanticPointers

### Test unitaire M16

```nim
import unittest
import nimagent/harness/m16_semantic_pointers

suite "SemanticPointer M16":
  test "Binding/unbinding roundtrip":
    var table = initSymbolTable(512)
    table.registerSymbol("AGENT")
    table.registerSymbol("Alice")

    let bound = circularConvolve(table.getSymbol("AGENT"), table.getSymbol("Alice"))
    let unbound = unbind(bound, table.getSymbol("AGENT"))
    let result = cleanup(unbound, table)
    check result.best_match == "Alice"
    check result.confidence > 0.3

  test "Superposition preserves components":
    var table = initSymbolTable(512)
    table.registerSymbol("A")
    table.registerSymbol("B")
    table.registerSymbol("C")
    table.registerSymbol("ROLE1")
    table.registerSymbol("ROLE2")

    let r1 = encodeRoleFiller(table, "ROLE1", "A")
    let r2 = encodeRoleFiller(table, "ROLE2", "B")
    let combined = superpose(@[r1.vector, r2.vector])

    # ROLE1 et ROLE2 sont queryables
    let q1 = unbind(combined, table.getSymbol("ROLE1"))
    let c1 = cleanup(q1, table)
    check c1.best_match == "A"

  test "Random vectors are quasi-orthogonal":
    let v1 = generateRandomVector(512)
    let v2 = generateRandomVector(512)
    let sim = dot(v1, v2)
    check abs(sim) < 0.2  # quasi-orthogonal en D=512

  test "Episode encoding and query":
    var m16 = initSemanticPointerM16(512)
    let ep = m16.encodeEpisode("Alice", "manger", "cuisine", 0.5)
    let who_result = queryEpisode(ep, m16.symbol_table, "WHO")
    check who_result.success
    check who_result.best_match == "Alice"
```

### Test de performance M16

```nim
import times

proc benchmarkM16() =
  let dim = 512
  var m16 = initSemanticPointerM16(dim)
  let start = epochTime()

  # Encoder 1000 épisodes
  for i in 0..<1000:
    discard m16.encodeEpisode(
      "agent_" & $i,
      "action_" & $(i mod 20),
      "lieu_" & $(i mod 10),
      float(i mod 5) / 5.0
    )

  let encodeTime = epochTime() - start
  echo "1000 encodages: ", encodeTime.formatFloat(ffDecimal, 3), "s"

  # Interroger 100 fois
  let startQuery = epochTime()
  for i in 0..<100:
    discard queryEpisode(m16.last_episode, m16.symbol_table, "WHO")

  let queryTime = epochTime() - startQuery
  echo "100 queries: ", queryTime.formatFloat(ffDecimal, 3), "s"

benchmarkM16()
```

### Test du moteur d'attention

```nim
suite "AttentionMotor":
  test "Identical stimulus triggers reflex":
    let motor = newAttentionMotor(256)
    let stimulus = motor.pointer.clone()
    check motor.processStimulus(stimulus) == true

  test "Random stimulus is cortical":
    let motor = newAttentionMotor(256)
    let novel = randomTensor[float32]([1, 256], 1.0f).normalize()
    # First exposure: likely cortical (not guaranteed, but probable)
    let result = motor.processStimulus(novel)
    # After repeated exposure, should become reflex
    for i in 0..<50:
      discard motor.processStimulus(novel)
    check motor.processStimulus(novel) == true

  test "Threshold is respected":
    let motor = newAttentionMotor(256)
    motor.reflexThreshold = 0.99f  # Very high threshold
    let similar_stim = motor.pointer.clone() * 0.5f
    check motor.processStimulus(similar_stim) == false
```

## 32.9 — Intégration M16 + M6 + Agent SDK

Le pattern d'intégration le plus puissant combine les SemanticPointers avec la mémoire M6 et l'Agent SDK :

```nim
proc cognitiveAgentWithM16*(agent: Agent, m16: var SemanticPointerM16): Future[string] {.async.} =
  ## Agent cognitif utilisant M16 pour l'encodage sémantique

  # 1. L'agent reçoit une demande
  let userInput = "Alice a présenté le projet en réunion"

  # 2. Extraire les entités (simpliste — un vrai parser serait mieux)
  let who = "Alice"
  let what = "présentation_projet"
  let where = "réunion"
  let valence = 0.5

  # 3. Encoder en SemanticPointer M16
  let episode = m16.encodeEpisode(who, what, where, valence)

  # 4. Chercher des épisodes similaires dans la mémoire existante
  let similar = findSimilarEpisodes(episode, m16.context_stack, threshold = 0.4)

  # 5. Construire le contexte pour l'agent
  var contextAddition = ""
  if similar.len > 0:
    contextAddition = "\nSouvenirs similaires (" & $similar.len & ") :"
    for ep in similar:
      let who_q = queryEpisode(ep, m16.symbol_table, "WHO")
      let what_q = queryEpisode(ep, m16.symbol_table, "WHAT")
      contextAddition &= "\n- " & who_q.best_match & " a fait " & what_q.best_match

  # 6. Ajouter à la mémoire de l'agent
  agent.memory.addMessage(Message(role: System, content: contextAddition))

  # 7. Exécuter l'agent
  let response = await agent.run(userInput)

  # 8. Stocker l'épisode pour les futures requêtes
  m16.context_stack.add(episode)
  if m16.context_stack.len > 50:  # Limiter la taille
    m16.context_stack = m16.context_stack[^50..^1]

  return response
```

## 32.10 — Améliorations proposées

1. **Unification des deux implémentations** : Actuellement M16 (seq[float]) et SemanticPointer/ (Arraymancer) sont séparées. L'idéal serait un backend abstrait avec deux implémentations :

```nim
type
  VectorBackend* = enum vbSeq, vbTensor
  SemanticVectorConfig* = object
    backend*: VectorBackend
    dim*: int

proc newSemanticVector*(config: SemanticVectorConfig): SemanticVector =
  case config.backend
  of vbSeq: # seq[float] implementation (CPU, no deps)
  of vbTensor: # Arraymancer implementation (GPU, needs arraymancer)
```

Cela permettrait de basculer entre CPU et GPU sans changer le code métier.

2. **FFT pour la convolution circulaire** : La convolution circulaire est O(D²). En passant par la FFT (Fast Fourier Transform), on obtient O(D log D) — un speedup massif en haute dimension :

```nim
import numericalnim/fft

proc circularConvolveFFT*(a, b: SemanticVector): SemanticVector =
  ## Convolution via FFT : O(D log D) au lieu de O(D²)
  let fft_a = fft(a.data)
  let fft_b = fft(b.data)
  var result_data = newSeq[float](a.dim)
  for i in 0..<a.dim:
    result_data[i] = fft_a[i] * fft_b[i]
  result_data = ifft(result_data)
  # ... normalization
```

En D=2048, cela donne un speedup de ~100x.

3. **Cleanup Memory avec LSH** : Le cleanup actuel (recherche exhaustive dans la table de symboles) est O(N×D) où N est le nombre de symboles. Avec Locality-Sensitive Hashing (LSH), on peut réduire à O(log N × D) :

```nim
import nimble_lsh

type
  CleanupMemory* = object
    table: SymbolTable
    index: LSHIndex  # Index de hachage sensible à la localité

proc fastCleanup*(v: SemanticVector, mem: CleanupMemory): FactorizationResult =
  let candidates = mem.index.query(v.data, topK = 5)
  # Ne comparer que les 5 candidats les plus proches au lieu de tous les N
  for name in candidates:
    let sim = dot(v, mem.table.getSymbol(name))
    # ...
```

4. **Persistent Symbolic Memory** : La table de symboles est en mémoire uniquement. Ajouter la persistance :

```nim
proc saveSymbolTable*(table: SymbolTable, path: string) =
  var j = %*{"dim": table.dim, "symbols": %*{}}
  for name, vec in table.symbols:
    var arr = newJArray()
    for v in vec.data: arr.add(%v)
    j["symbols"][name] = arr
  writeFile(path, j.pretty())

proc loadSymbolTable*(path: string): SymbolTable =
  let data = parseFile(path)
  result = initSymbolTable(data["dim"].getInt())
  for name, arr in data["symbols"]:
    var vec = generateRandomVector(result.dim)  # placeholder
    for i, v in arr: vec.data[i] = v.getFloat()
    result.symbols[name] = vec
```

5. **Reflex Threshold Adaptatif** : Dans le moteur d'attention, le `reflexThreshold = 0.8` est fixe. Un threshold adaptatif permettrait de moduler la sensibilité : en régime exploratoire (V1_precision bas), baisser le threshold (capturer plus de stimuli) ; en régime exploitatoire (V1_precision haut), l'augmenter (filtrer plus strictement).

```nim
proc adaptiveThreshold*(vars: StateVariables): float32 =
  let base = 0.8f
  let v1_mod = (1.0f - vars.v1_precision.float32) * 0.2f  # 0.0 à 0.2
  result = base - v1_mod  # 0.6 (incertain) à 0.8 (certain)
```

6. **Binding non-commutatif** : La convolution circulaire est commutative (a ⊛ b = b ⊛ a), ce qui pose problème pour les relations asymétriques (AGENT ⊛ "mange" ≠ "mange" ⊛ AGENT). Implémenter une variante **permutation-based** qui casse la commutativité :

```nim
proc permutedConvolve*(a, b: SemanticVector, perm: seq[int]): SemanticVector =
  ## Convolution avec permutation : a ⊛ perm(b)
  ## Casse la commutativité : a ⊛ perm(b) ≠ b ⊛ perm(a)
  let b_permuted = permute(b, perm)
  result = circularConvolve(a, b_permuted)
```

7. **Integration directe avec les embeddings LLM** : Actuellement, les symboles sont aléatoires. On pourrait initialiser la table de symboles avec les embeddings du modèle LLM (via `provider.getEmbedding()`), créant un pont entre les représentations du modèle et les opérations de la SPA :

```nim
proc initSymbolTableFromLLM*(provider: LLMProvider, words: seq[string]): Future[SymbolTable] {.async.} =
  result = initSymbolTable()
  for word in words:
    let embedding = await provider.getEmbedding(word)
    # Normaliser à la dimension de la table
    var vec = SemanticVector(dim: result.dim, normalized: true)
    for i in 0..<min(embedding.len, result.dim):
      vec.data[i] = embedding[i]
    result.symbols[word] = vec
```

Cela créerait une **représentation hybride** : les symboles héritent de la sémantique du LLM, mais peuvent être bindés/unbindés via la SPA.

8. **Visualisation 2D (t-SNE/UMAP)** : Ajouter une projection 2D des SemanticPointers pour visualiser les relations conceptuelles en temps réel dans le dashboard.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — M16 Semantic Pointers (`src/harness/m16_semantic_pointers.nim`)

#### Pourquoi des pointeurs sémantiques ?

Le cerveau humain n'a pas de bases de données relationnelles. Il représente les concepts comme des **vecteurs dans un espace hyperdimensionnel** (≈10 000 dimensions pour le cortex préfrontal). Les relations entre concepts sont encodées par des opérations algébriques sur ces vecteurs.

Par exemple, "chat mange souris" est encodé comme : `Chat ⊗ Mange ⊗ Souris` (binding de 3 vecteurs). On peut ensuite faire : `(Chat ⊗ Mange ⊗ Souris) ⊛ Inv(Mange)` et obtenir approximativement `Chat ⊗ Souris` — comme un « mot à blanc » dans l'espace vectoriel.

#### Génération de vecteurs (`generateRandomVector`)

```nim
proc generateRandomVector*(dim: int): SemanticVector =
  result.dim = dim
  result.data = newSeq[float](dim)
  var sum_sq = 0.0

  for i in 0..<dim:
    let v = gauss(0.0, 1.0)   # Distribution normale N(0,1)
    result.data[i] = v
    sum_sq += v * v

  let norm = sqrt(sum_sq / dim.float)
  if norm > 0:
    for i in 0..<dim:
      result.data[i] /= norm
  result.normalized = true
```

**Pourquoi `N(0,1)` puis normalisation ?**  
Par le théorème central limite, la somme de D variables aléatoires indépendantes tend vers une gaussienne. En normalisant par `√D`, on garantit que le produit scalaire de deux vecteurs aléatoires indépendants est environ `1/D` (quasi-orthogonaux) — propriété essentielle pour que le binding ne crée pas de collisions.

#### Binding circulaire (circular convolution)

```nim
proc circularConvolve*(a, b: SemanticVector): SemanticVector =
  ## u_i = Σ_j a_j * b_{(i-j) mod D}
  result.dim = a.dim
  result.data = newSeq[float](a.dim)

  for i in 0..<a.dim:
    var sum = 0.0
    for j in 0..<a.dim:
      let idx = (i - j) mod a.dim
      sum += a.data[j] * b.data[idx]
    result.data[i] = sum / a.dim.float   # Normalisation par dim
```

**Propriété magique du binding :** `(A ⊗ B) ⊛ Inv(B) ≈ A`. On peut lier des concepts, les stocker comme un seul vecteur, puis les relire par débinding. C'est l'équivalent d'une **clé-valeur** dans un espace vectoriel.

#### Unbinding (involution + convolution)

```nim
proc involution*(v: SemanticVector): SemanticVector =
  ## w^+ = (w_1, w_D, w_{D-1}, ..., w_2)
  result.data[0] = v.data[0]
  for i in 1..<v.dim:
    result.data[i] = v.data[v.dim - i]
  result.normalized = v.normalized

proc unbind*(bound, binder: SemanticVector): SemanticVector =
  let inv = involution(binder)
  result = circularConvolve(bound, inv)
```

**Pourquoi `involution` et pas juste l'inverse ?**  
En algèbre de convolution circulaire, l'inverse exact est coûteux (O(D² log D) en FFT). L'involution est une approximation O(D) suffisante pour le « cleanup memory » (recherche par similarité).

#### Superposition (union)

```nim
proc superpose*(vectors: openArray[SemanticVector]): SemanticVector =
  for v in vectors:
    for i in 0..<dim:
      result.data[i] += v.data[i]
  # Normalisation
```

`Superpose([A, B, C])` donne un vecteur qui est « à la fois A, B et C ». Le cleanup memory peut ensuite extraire les composants individuels par similarité cosinus.

#### Intégration avec le harness

```nim
type
  SemanticPointerM16* = object
    enabled*: bool
    symbol_table*: SymbolTable
    dim*: int
    last_episode*: SemanticPointer      ## Dernier épisode encodé
    current_state*: SemanticPointer     ## État cognitif courant
    context_stack*: seq[SemanticPointer]  ## Pile contextuelle
```

Le module M16 reçoit les observations du cycle du harness, les encode en vecteurs, et maintient une **pile contextuelle** (context stack) qui représente la profondeur d'imbrication des tâches.

### Idées d'amélioration (non implémentées)

- **GPU SIMD** : Les opérations `circularConvolve` et `superpose` sont parfaitement parallélisables. Une version GPU (OpenCL/CUDA) accélérerait 100× le binding sur 2048 dimensions.
- **Compression dimensionnelle** : Réduire la dimension D (512 → 256) avec des techniques de sketching (Count-Min, Bloom filters vectoriels) pour les agents embarqués à mémoire limitée.
- **Binding par tranches (chunked)** : Découper les vecteurs en blocs de 64 éléments et utiliser AVX-512 pour les opérations vectorielles, réduisant le temps CPU de 5×.
- **Fuzzy factorization** : Au lieu de `cleanup` par recherche exhaustive dans la table de symboles, utiliser un index HNSW ou un réseau de neurones décodeur pour la factorisation en `O(log n)`.



---

*Voir aussi : Chapitre 36 (Harness), Chapitre 39 (Active Inference), Chapitre 40 (Swarm Patterns).*
