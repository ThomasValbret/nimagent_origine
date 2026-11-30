## Chapitre 19 — Mémoire de travail : Le focus attentionnel

### 14.1. WMItem, BindingType, WorkingMemory

La mémoire de travail modélise le **focus attentionnel** — un nombre limité de «slots» qui contiennent les informations actuellement actives :

```nim
type
  BindingType* = enum
    btNone        # Non lié
    btGoal        # Lié à un objectif
    btStimulus    # Injecté par un stimulus externe
    btRetrieved   # Rapporté de la mémoire à long terme
    btInferred    # Déduit par raisonnement

  WMItem* = object
    content*: string            # Contenu de l'item
    activation*: float          # Niveau d'activation (0.0–1.0)
    binding*: BindingType       # Type de liaison
    timestamp*: float           # Moment de l'insertion
    last_rehearsal*: float      # Dernière répétition (refresh)
    source_id*: string          # ID de la source (épisode, concept…)
    semantic_ptr*: seq[float32] # Pointeur sémantique (M16)

  WorkingMemory* = ref object
    max_slots*: int             # Nombre max de slots (défaut: 7±2 comme humain)
    slots*: seq[Option[WMItem]] # Les slots
    slot_count*: int            # Slots occupés
    focus_index*: int           # Index du slot focal
    decay_rate*: float          # Taux de décroissance temporelle
    rehearsal_rate*: float      # Taux de rafraîchissement par répétition
```

### 14.2. loadIntoSlot(), maintain(), bindToGoal()

```nim
# Charger un item dans un slot
wm.loadIntoSlot("Le fichier main.nim contient une erreur de type", activation = 0.9)

# Maintenir la mémoire de travail (décroissance + répétition)
wm.maintain()
# Les items peu activés décroissent. Les items récemment répétés restent actifs.

# Lier un item à l'objectif courant
wm.bindToGoal("Corriger l'erreur de type dans main.nim")
# Les items liés à l'objectif ont une activation renforcée
```

### 14.3. setFocus(), getFocused(), getActiveItems()

```nim
# Définir le focus sur l'item le plus pertinent
wm.setFocus(2)  # Focus sur le slot 2

# Obtenir l'item focal
let focused = wm.getFocused()
if focused.isSome:
  echo "Focus: ", focused.get().content

# Obtenir tous les items actifs (activation > seuil)
let active = wm.getActiveItems(threshold = 0.3)
for item in active:
  echo item.content, " (activation: ", item.activation, ")"
```

### 14.4. encodeWithM16() — Liaison aux SemanticPointers

```nim
proc encodeWithM16*(item: WMItem, dim: int = 512): seq[float32]
proc querySimilarInWM*(wm: WorkingMemory, query: seq[float32], topK: int = 3): seq[WMItem]
```

Ces fonctions relient la mémoire de travail aux SemanticPointers du harness. Chaque item peut être encodé en un vecteur, et on peut chercher dans la WM par similarité vectorielle :

```nim
# Encoder un item en vecteur sémantique
let vec = wm.encodeWithM16(item, dim = 512)

# Chercher les items WM similaires à un vecteur requête
let similaires = wm.querySimilarInWM(queryVec, topK = 3)
```

### 14.5. Décroissance temporelle et répétition

La mémoire de travail simule la **décroissance temporelle** comme dans le cerveau humain :

```
Activation initiale: 0.9
Après 1 cycle:       0.9 × (1 - decay_rate) = 0.81
Après 2 cycles:      0.81 × (1 - decay_rate) = 0.73
...
Après N cycles:       0.9 × (1 - decay_rate)^N
```

La **répétition** (rehearsal) renverse la décroissance :
```
activation = activation × (1 - decay_rate) + rehearsal_rate
```

Les items répétés (par exemple, l'objectif courant) restent actifs. Les items ignorés finissent par tomber en dessous du seuil et sont «oubliés».

### 14.6. Exemple : Agent avec attention sélective

```nim
import nimagent

proc main() {.async.} =
  let wm = newWorkingMemory(max_slots = 7)

  # Charger le contexte de la tâche
  wm.loadIntoSlot("Objectif: Écrire un serveur HTTP en Nim", activation = 1.0)
  wm.bindToGoal("Écrire un serveur HTTP en Nim")

  wm.loadIntoSlot("Besoin: module asynchttpserver", activation = 0.8)
  wm.loadIntoSlot("Contrainte: port 8080", activation = 0.7)
  wm.loadIntoSlot("Style: code propre et commenté", activation = 0.5)

  # Maintenir la mémoire (décroissance)
  wm.maintain()

  # Déplacer le focus
  let focused = wm.getFocused()
  if focused.isSome:
    echo "Focus actuel: ", focused.get().content

  # Générer le contexte pour le LLM
  let contextStr = wm.toContextString()
  echo "Contexte de travail:\n", contextStr

  # Vérifier les stats
  let stats = wm.getStats()
  echo "Slots: ", stats["used"], "/", stats["max"]

  # Sauvegarder
  wm.saveToDisk("working_memory.json")

waitFor main()
```

### 14.7. Améliorations proposées

1. **Taille dynamique** : Ajuster `max_slots` automatiquement selon la complexité de la tâche (7±2 comme Miller, mais adaptatif).
2. **Gestion de la concurrence** : Priorité pour les items `btGoal` quand tous les slots sont occupés.
3. **Chunking** : Combiner automatiquement des items liés en un seul «chunk» (ex: "port 8080" + "asynchttpserver" → "serveur sur port 8080").
4. **Intégration directe avec l'Agent** : Un hook `onCycleEnd` qui alimente automatiquement la WM.
5. **Suspension/reprise** : Mettre en pause des items (désactivation temporaire) et les réactiver plus tard.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Mémoire de travail (`src/memory/working.nim`)

#### Slots limités (loi de Miller)

```nim
type
  WMItem* = object
    content*: string
    activation*: float
    binding*: BindingType        ## btGoal, btStimulus, btRetrieved, btInferred
    timestamp*: float
    last_rehearsal*: float
    source_id*: string
    semantic_ptr*: Option[SemanticPointer]

  WorkingMemory* = ref object
    slots*: array[9, WMItem]       ## 7±2 items max (Miller's law)
    slot_count*: int
    focus_index*: int
    decay_rate*: float            ## 0.1 par seconde
    rehearsal_rate*: float        ## 0.2 par réhéarsal
    max_slots*: int               ## Par défaut 7
```

**Pourquoi `array[9, WMItem]` et pas `seq[WMItem]` ?**  
Parce que la taille est fixe. En mémoire, un `array` est alloué sur la stack ou ligne dans l'objet, alors qu'un `seq` est un pointeur vers un heap allocation. Avec un `array`, pas de fragmentation mémoire, pas de reallocation, et accès O(1) prévisible.

#### Remplacement du plus faible

```nim
proc loadIntoSlot*(wm: WorkingMemory, content: string, binding: BindingType = btNone) =
  let idx = findEmptySlot(wm)
  let now = epochTime()
  if idx >= 0:
    wm.slots[idx] = WMItem(content: content, activation: 1.0, ...)
  else:
    let victim = findWeakestSlot(wm)
    wm.slots[victim] = WMItem(content: content, activation: 1.0, ...)
```

Quand tous les slots sont pleins, le nouveau contenu **évince** le slot avec l'activation la plus faible. C'est l'équivalent de l'**interférence** en psychologie cognitive.

#### Décroissance et réhéarsal

```nim
proc updateActivation*(wm: WorkingMemory, dt: float) =
  ## Applique la loi de décroissance exponentielle
  for i in 0 ..< wm.max_slots:
    if wm.slots[i].activation > 0.0:
      wm.slots[i].activation *= exp(-wm.decay_rate * dt)
      if wm.slots[i].activation < 0.05:
        wm.slots[i].activation = 0.0   ## Oubli effectif
```

La décroissance suit `exp(-λt)` (Ebbinghaus). Sans réhéarsal (`rehearsal_rate`), un item disparaît en ~20 secondes.

### Idées d'amélioration (non implémentées)

- **Chunking** : Combiner plusieurs items liés en un seul chunk (ex: "1-2-3-4-5" devient « la séquence 1-5 »), augmentant la capacité effective de 7 à 7 chunks.
- **Modalités séparées** : Avoir un WM visuel (images) et un WM verbal (mots), comme le modèle de Baddeley, au lieu d'un seul WM textuel.



---

*Voir aussi : Chapitre 18 (Sémantique), Chapitre 20 (Procédurale), Chapitre 21 (Prospective).*
