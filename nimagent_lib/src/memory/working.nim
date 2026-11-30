## M6a - Working Memory (Mémoire de Travail)
## ======================================
##
# Scratchpad temporaire limité (7±2 items)
# Système de slots avec réhéarsal et binding au but
# Intégration obligatoire avec M16 Semantic Pointers
##

import std/[times, math, json, options, algorithm, strutils, os]
import ../cognitive_harness/m16_semantic_pointers

type
  BindingType* = enum
    btNone        ## Aucun binding
    btGoal        ## Lie au but courant
    btStimulus    ## Lie à stimulus récent
    btRetrieved   ## Recupere de mémoire longue
    btInferred    ## Infere par raisonnement

  WMItem* = object
    # Item dans la mémoire de travail
    content*: string              ## Contenu textuel
    activation*: float            ## 0.0 (oubli) à 1.0 (actif)
    binding*: BindingType         ## Type de liaison
    timestamp*: float             ## Creation
    last_rehearsal*: float        ## Dernier réhéarsal
    source_id*: string            ## ID source (observation, retrieval, etc.)
    semantic_ptr*: Option[SemanticPointer]

  WorkingMemory* = ref object
    # Memoire de travail type "scratchpad"
    slots*: array[9, WMItem]      ## 7±2 items max (Miller's law)
    slot_count*: int              ## Nombre de slots utilisés
    focus_index*: int             ## Slot actuellement focalisé
    decay_rate*: float            ## Taux de décroissance (par seconde)
    rehearsal_rate*: float        ## Gain lors réhéarsal
    max_slots*: int               ## Limite effective (par défaut 7)

    rehearsal_count*: int
    decay_events*: int

proc newWorkingMemory*(maxSlots: int = 7, decayRate: float = 0.1): WorkingMemory =
  # Crée une nouvelle mémoire de travail
  assert maxSlots <= 9, "Working memory: max 9 slots"
  WorkingMemory(
    slots: default(array[9, WMItem]),
    slot_count: 0,
    focus_index: -1,
    decay_rate: decayRate,
    rehearsal_rate: 0.2,
    max_slots: maxSlots,
    rehearsal_count: 0,
    decay_events: 0
  )

proc findEmptySlot(wm: WorkingMemory): int =
  # Trouve un slot vide ou retourne -1
  for i in 0..<wm.max_slots:
    if wm.slots[i].activation <= 0.1:
      return i
  return -1

proc findWeakestSlot(wm: WorkingMemory): int =
  # Trouve le slot avec activation la plus faible
  var minIdx = 0
  var minAct = wm.slots[0].activation
  for i in 1..<wm.max_slots:
    if wm.slots[i].activation < minAct:
      minAct = wm.slots[i].activation
      minIdx = i
  return minIdx

proc loadIntoSlot*(wm: WorkingMemory, content: string, binding: BindingType = btNone,
                   sourceId: string = "", spa: Option[SemanticPointer] = none(SemanticPointer)) =
  # Charge un item dans la mémoire de travail
  let idx = findEmptySlot(wm)
  let now = epochTime()

  if idx >= 0:
    # Slot disponible
    wm.slots[idx] = WMItem(
      content: content,
      activation: 1.0,
      binding: binding,
      timestamp: now,
      last_rehearsal: now,
      source_id: sourceId,
      semantic_ptr: spa
    )
    wm.focus_index = idx
    if idx >= wm.slot_count:
      wm.slot_count = idx + 1
  else:
    # Remplacement du plus faible (forgetting)
    let weakest = findWeakestSlot(wm)
    wm.slots[weakest] = WMItem(
      content: content,
      activation: 1.0,
      binding: binding,
      timestamp: now,
      last_rehearsal: now,
      source_id: sourceId,
      semantic_ptr: spa
    )
    wm.focus_index = weakest
    wm.decay_events += 1

proc maintain*(wm: WorkingMemory) =
  # Maintenance (réhéarsal) de la mémoire de travail
  ## À appeler régulièrement dans la boucle cognitive
  let now = epochTime()

  for i in 0..<wm.max_slots:
    if wm.slots[i].activation > 0.0:
      # Décroissance temporelle
      let elapsed = now - wm.slots[i].last_rehearsal
      wm.slots[i].activation *= (1.0 - wm.decay_rate * elapsed.float)

      # Renforcement si focus
      if i == wm.focus_index:
        wm.slots[i].activation = min(1.0, wm.slots[i].activation + wm.rehearsal_rate)
        wm.slots[i].last_rehearsal = now
        wm.rehearsal_count += 1

      # Suppression si trop faible
      if wm.slots[i].activation < 0.05:
        wm.slots[i] = default(WMItem)
        if i == wm.slot_count - 1:
          wm.slot_count -= 1

proc bindToGoal*(wm: WorkingMemory, slotIdx: int, goalId: string) =
  # Lie un item à un but (encodage profond)
  if slotIdx >= 0 and slotIdx < wm.max_slots and wm.slots[slotIdx].activation > 0.1:
    wm.slots[slotIdx].binding = btGoal
    wm.slots[slotIdx].activation = 1.0  ## Renforcement
    wm.focus_index = slotIdx

proc setFocus*(wm: WorkingMemory, slotIdx: int) =
  # Déplace le focus attentionnel
  if slotIdx >= 0 and slotIdx < wm.max_slots and wm.slots[slotIdx].activation > 0.1:
    wm.focus_index = slotIdx
    wm.slots[slotIdx].last_rehearsal = epochTime()

proc getFocused*(wm: WorkingMemory): WMItem =
  # Récupère l'item actuellement focalisé
  if wm.focus_index >= 0 and wm.focus_index < wm.max_slots:
    return wm.slots[wm.focus_index]
  return default(WMItem)

proc getActiveItems*(wm: WorkingMemory): seq[WMItem] =
  # Récupère tous les items actifs
  result = @[]
  for i in 0..<wm.max_slots:
    if wm.slots[i].activation > 0.2:
      result.add(wm.slots[i])

  # Tri par activation decroissante
  algorithm.sort(result, proc (a, b: WMItem): int =
    cmp(b.activation, a.activation)
  )

proc getBoundToGoal*(wm: WorkingMemory): seq[WMItem] =
  # Récupère les items liés au but courant
  result = @[]
  for i in 0..<wm.max_slots:
    if wm.slots[i].activation > 0.2 and wm.slots[i].binding == btGoal:
      result.add(wm.slots[i])

proc clear*(wm: WorkingMemory) =
  # Vide la mémoire de travail
  for i in 0..<wm.max_slots:
    wm.slots[i] = default(WMItem)
  wm.slot_count = 0
  wm.focus_index = -1

proc toContextString*(wm: WorkingMemory): string =
  # Convertit en string pour injection dans prompt LLM
  var parts: seq[string] = @[]

  let active = getActiveItems(wm)
  if active.len == 0:
    return ""

  parts.add("[Mémoire de Travail Active]:")
  for item in active:
    let bindingLabel = case item.binding:
      of btGoal: " [BUT]"
      of btStimulus: " [STIMULUS]"
      of btRetrieved: " [RAPPELÉ]"
      of btInferred: " [INFÉRÉ]"
      else: ""
    parts.add("- " & item.content & bindingLabel & " (act: " &
              $item.activation & ")")

  return parts.join("\n")

proc getStats*(wm: WorkingMemory): JsonNode =
  # Statistiques pour télémétrie/debug
  var activeCount = 0
  var boundCount = 0
  var totalActivation = 0.0

  for i in 0..<wm.max_slots:
    if wm.slots[i].activation > 0.2:
      activeCount += 1
      totalActivation += wm.slots[i].activation
      if wm.slots[i].binding == btGoal:
        boundCount += 1

  %*{
    "slot_count": wm.slot_count,
    "active_items": activeCount,
    "focus_index": wm.focus_index,
    "bound_to_goal": boundCount,
    "avg_activation": if activeCount > 0: totalActivation / activeCount.float else: 0.0,
    "rehearsal_count": wm.rehearsal_count,
    "decay_events": wm.decay_events
  }

proc saveToDisk*(wm: WorkingMemory, filepath: string) =
  # Persiste la memoire de travail
  var slotsJson = newJArray()
  for i in 0..<wm.max_slots:
    if wm.slots[i].activation > 0.0:
      slotsJson.add(%*{
        "index": i,
        "content": wm.slots[i].content,
        "activation": wm.slots[i].activation,
        "binding": $wm.slots[i].binding,
        "timestamp": wm.slots[i].timestamp,
        "source_id": wm.slots[i].source_id
      })

  let data = %*{
    "slots": slotsJson,
    "slot_count": wm.slot_count,
    "focus_index": wm.focus_index,
    "rehearsal_count": wm.rehearsal_count,
    "decay_events": wm.decay_events
  }
  writeFile(filepath, data.pretty())

proc loadFromDisk*(wm: WorkingMemory, filepath: string) =
  # Charge la memoire de travail
  if not fileExists(filepath): return

  let data = parseFile(filepath)
  clear(wm)

  if data.hasKey("slots"):
    for j in data["slots"]:
      let idx = j["index"].getInt()
      if idx >= 0 and idx < wm.max_slots:
        wm.slots[idx].content = j["content"].getStr()
        wm.slots[idx].activation = j["activation"].getFloat()
        let bindingStr = j["binding"].getStr()
        for b in BindingType:
          if $b == bindingStr:
            wm.slots[idx].binding = b
            break
        wm.slots[idx].timestamp = j["timestamp"].getFloat()
        wm.slots[idx].source_id = j["source_id"].getStr()

  if data.hasKey("slot_count"):
    wm.slot_count = data["slot_count"].getInt()
  if data.hasKey("focus_index"):
    wm.focus_index = data["focus_index"].getInt()
  if data.hasKey("rehearsal_count"):
    wm.rehearsal_count = data["rehearsal_count"].getInt()
  if data.hasKey("decay_events"):
    wm.decay_events = data["decay_events"].getInt()

## ============================================================================
# Intégration avec M16 Semantic Pointers
## ============================================================================

proc encodeWithM16*(wm: WorkingMemory, spa: var SemanticPointerM16,
                    slotIdx: int): Option[SemanticPointer] =
  # Encode un slot de working memory avec pointeurs sémantiques
  if slotIdx >= 0 and slotIdx < wm.max_slots and wm.slots[slotIdx].activation > 0.1:
    let item = wm.slots[slotIdx]
    # Note: `where` est un mot-cle Nim, on utilise backticks
    return some(encodeEpisode(spa,
      who = "working_memory",
      what = item.content,
      `where` = "slot_" & $slotIdx,
      valence = item.activation
    ))
  return none(SemanticPointer)

proc querySimilarInWM*(wm: WorkingMemory, spa: SemanticPointerM16,
                       query: SemanticPointer, threshold: float = 0.3): seq[tuple[item: WMItem, sim: float]] =
  # Recherche les items similaires dans WM via M16
  result = @[]
  for i in 0..<wm.max_slots:
    if wm.slots[i].activation > 0.1 and wm.slots[i].semantic_ptr.isSome:
      let sim = dot(query.vector, wm.slots[i].semantic_ptr.get().vector)
      if sim > threshold:
        result.add((wm.slots[i], sim))

  # Tri par similarité
  result.sort(proc (a, b: tuple[item: WMItem, sim: float]): int =
    cmp(b.sim, a.sim)
  )
