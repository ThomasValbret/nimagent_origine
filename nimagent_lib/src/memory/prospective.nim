## M6e - Prospective Memory (Mémoire Prospective)
## ==============================================
##
# Memoire pour les intentions et rappels futurs
## "Se souvenir de se souvenir" - déclencheurs temporels ou événementiels
# Binding avec M6a Working Memory pour rappels actifs
##

import std/[tables, times, json, math, algorithm, strutils, os, sequtils]
import ../cognitive_harness/harness_types

type
  ProspectiveTrigger* = enum
    # Types de declencheurs pour intentions
    ptTimeBased,      ## Declenchement à date/heure spécifique
    ptEventBased,     ## Sur événement externe
    ptConditionBased, ## Sur condition remplie
    ptLocationBased,  ## Sur changement de contexte spatial
    ptIntervalBased   ## Répétition périodique

  ProspectiveStatus* = enum
    # Statut d'une intention prospective
    psPending,     ## En attente
    psTriggered,   ## Déclenchée (en cours de traitement)
    psCompleted,   ## Réalisée
    psExpired,     ## Expirée sans réalisation
    psCancelled    ## Annulée

  ProspectiveIntention* = object
    # Intention à réaliser dans le futur
    id*: string
    description*: string
    created_at*: float
    target_time*: float          ## Pour déclenchements temporels
    deadline*: float              ## Date limite d'expiration

    # Declencheur
    trigger_type*: ProspectiveTrigger
    trigger_condition*: string    ## Description condition ("when X happens")
    trigger_payload*: JsonNode   ## Données pour évaluation condition

    # Action associee
    action_type*: PolicyType      ## Type d'action à effectuer
    action_params*: JsonNode      ## Paramètres de l'action
    priority*: float             ## 0.0 à 1.0

    # Metriques
    status*: ProspectiveStatus
    triggered_at*: float         ## Quand déclenchée
    completed_at*: float         ## Quand complétée
    retry_count*: int            ## Tentatives de rappel
    max_retries*: int            ## Max tentatives

    # Contexte de création (pour reconstruction)
    source_context*: string       ## Contexte où créée
    original_binding*: string     ## Binding WM d'origine

  ProspectiveMemory* = ref object
    # Memoire prospective - gestionnaire d'intentions
    intentions*: Table[string, ProspectiveIntention]

    # Indexation
    by_status*: Table[ProspectiveStatus, seq[string]]
    by_trigger*: Table[ProspectiveTrigger, seq[string]]

    # Surveillance
    check_interval_ms*: float    ## Fréquence vérification
    last_check*: float

    # Politique de rappel
    reminder_stages*: seq[float]  ## Délais rappels avant deadline (s)
    urgency_threshold*: float     ## Seuil activation urgence

proc newProspectiveMemory*(checkIntervalMs: float = 100.0): ProspectiveMemory =
  # Crée une nouvelle mémoire prospective
  ProspectiveMemory(
    intentions: initTable[string, ProspectiveIntention](),
    by_status: initTable[ProspectiveStatus, seq[string]](),
    by_trigger: initTable[ProspectiveTrigger, seq[string]](),
    check_interval_ms: checkIntervalMs,
    last_check: 0.0,
    reminder_stages: @[3600.0, 900.0, 300.0, 60.0],  ## 1h, 15min, 5min, 1min
    urgency_threshold: 0.7
  )

proc indexIntention(pm: ProspectiveMemory, id: string) =
  # Indexe une intention par statut et type de déclencheur
  if not pm.intentions.hasKey(id): return

  let intention = pm.intentions[id]

  # Index par statut
  if not pm.by_status.hasKey(intention.status):
    pm.by_status[intention.status] = @[]
  pm.by_status[intention.status].add(id)

  # Index par type de déclencheur
  if not pm.by_trigger.hasKey(intention.trigger_type):
    pm.by_trigger[intention.trigger_type] = @[]
  pm.by_trigger[intention.trigger_type].add(id)

proc addIntention*(pm: ProspectiveMemory, id, description: string,
                  triggerType: ProspectiveTrigger,
                  targetTime: float, deadline: float,
                  actionType: PolicyType, priority: float = 0.5): ProspectiveIntention =
  # Ajoute une nouvelle intention prospective
  let now = epochTime()

  var intention = ProspectiveIntention(
    id: id,
    description: description,
    created_at: now,
    target_time: targetTime,
    deadline: deadline,
    trigger_type: triggerType,
    trigger_condition: "",
    trigger_payload: newJObject(),
    action_type: actionType,
    action_params: newJObject(),
    priority: priority,
    status: psPending,
    triggered_at: 0.0,
    completed_at: 0.0,
    retry_count: 0,
    max_retries: 3,
    source_context: "",
    original_binding: ""
  )

  pm.intentions[id] = intention
  indexIntention(pm, id)

  return intention

proc addTimeBasedIntention*(pm: ProspectiveMemory, id, description: string,
                            targetTime: float, actionType: PolicyType,
                            priority: float = 0.5): ProspectiveIntention =
  # Ajoute une intention à exécuter à un moment précis
  let deadline = targetTime + 300.0  ## 5 min de marge après target
  return addIntention(pm, id, description, ptTimeBased,
                      targetTime, deadline, actionType, priority)

proc addEventBasedIntention*(pm: ProspectiveMemory, id, description: string,
                             eventCondition: string,
                             actionType: PolicyType,
                             priority: float = 0.5): ProspectiveIntention =
  # Ajoute une intention déclenchée par événement
  let now = epochTime()
  var intention = addIntention(pm, id, description, ptEventBased,
                               now + 86400.0,  ## 24h par défaut
                               now + 172800.0, ## 48h deadline
                               actionType, priority)
  intention.trigger_condition = eventCondition
  pm.intentions[id] = intention
  return intention

proc shouldCheckNow*(pm: ProspectiveMemory): bool =
  # Détermine si une vérification des intentions est nécessaire
  let now = epochTime()
  let elapsed_ms = (now - pm.last_check) * 1000.0
  return elapsed_ms >= pm.check_interval_ms

proc evaluateCondition*(condition: string, contextData: JsonNode): bool =
  # Évalue une condition complexe (simplifié)
  # Vérifie si la condition apparaît dans les données de contexte
  if contextData.hasKey("condition"):
    return contextData["condition"].getStr() == condition
  return false

type
  TriggeredIntention* = object
    # Intention déclenchée prête à être traitée
    intention*: ProspectiveIntention
    urgency*: float              ## Niveau d'urgence calculé
    time_to_deadline*: float     ## Temps restant avant expiration

proc checkAndTrigger*(pm: ProspectiveMemory, currentTime: float,
                      contextData: JsonNode = newJObject()): seq[TriggeredIntention] =
  # Vérifie les intentions et déclenche celles qui sont mûres
  result = @[]
  pm.last_check = currentTime

  if not pm.by_status.hasKey(psPending):
    return result

  var triggered: seq[string] = @[]

  for id in pm.by_status[psPending]:
    if not pm.intentions.hasKey(id): continue

    var intention = pm.intentions[id]
    var should_trigger = false
    var urgency = 0.0

    case intention.trigger_type:
    of ptTimeBased:
      # Declenchement temporel
      if currentTime >= intention.target_time:
        should_trigger = true
        urgency = 1.0
      else:
        # Calcul urgence approche deadline
        let time_left = intention.deadline - currentTime
        if time_left < pm.reminder_stages[^1]:  ## Dernier stage
          urgency = 1.0 - (time_left / pm.reminder_stages[^1])

    of ptEventBased:
      # Évaluation condition événement
      # Simplifié: vérification pattern matching dans contextData
      if contextData.hasKey("event_type"):
        let eventType = contextData["event_type"].getStr()
        if eventType in intention.trigger_condition:
          should_trigger = true
          urgency = 0.8

    of ptConditionBased:
      # Évaluation condition complexe
      should_trigger = evaluateCondition(intention.trigger_condition, contextData)
      if should_trigger:
        urgency = 0.9

    of ptLocationBased:
      # Changement de contexte spatial
      if contextData.hasKey("location"):
        let current_loc = contextData["location"].getStr()
        if current_loc == intention.trigger_condition:
          should_trigger = true
          urgency = 0.7

    of ptIntervalBased:
      # Répétition périodique
      let elapsed = currentTime - intention.created_at
      if elapsed >= intention.target_time:
        should_trigger = true
        urgency = 0.6

    # Vérification expiration
    if currentTime > intention.deadline:
      intention.status = psExpired
      pm.intentions[id] = intention
      continue

    # Declenchement si conditions remplies
    if should_trigger and urgency >= pm.urgency_threshold:
      intention.status = psTriggered
      intention.triggered_at = currentTime
      pm.intentions[id] = intention

      # Mise à jour index statut
      if pm.by_status.hasKey(psPending):
        pm.by_status[psPending] = pm.by_status[psPending].filterIt(it != id)
      if not pm.by_status.hasKey(psTriggered):
        pm.by_status[psTriggered] = @[]
      pm.by_status[psTriggered].add(id)

      let time_to_deadline = intention.deadline - currentTime
      result.add(TriggeredIntention(
        intention: intention,
        urgency: urgency,
        time_to_deadline: time_to_deadline
      ))

  # Tri par urgence (plus urgentes d'abord)
  result.sort(proc (a, b: TriggeredIntention): int =
    cmp(b.urgency, a.urgency)
  )

proc markCompleted*(pm: ProspectiveMemory, id: string, success: bool = true) =
  # Marque une intention comme complétée
  if not pm.intentions.hasKey(id): return

  pm.intentions[id].status = psCompleted
  pm.intentions[id].completed_at = epochTime()

  # Mise à jour index
  if pm.by_status.hasKey(psTriggered):
    pm.by_status[psTriggered] = pm.by_status[psTriggered].filterIt(it != id)
  if not pm.by_status.hasKey(psCompleted):
    pm.by_status[psCompleted] = @[]
  pm.by_status[psCompleted].add(id)

proc cancelIntention*(pm: ProspectiveMemory, id: string) =
  # Annule une intention
  if not pm.intentions.hasKey(id): return

  pm.intentions[id].status = psCancelled

  # Mise à jour index
  for status in ProspectiveStatus:
    if pm.by_status.hasKey(status):
      pm.by_status[status] = pm.by_status[status].filterIt(it != id)
  if not pm.by_status.hasKey(psCancelled):
    pm.by_status[psCancelled] = @[]
  pm.by_status[psCancelled].add(id)

proc getPendingCount*(pm: ProspectiveMemory): int =
  # Nombre d'intentions en attente
  if pm.by_status.hasKey(psPending):
    return pm.by_status[psPending].len
  return 0

proc getUrgentIntentions*(pm: ProspectiveMemory, currentTime: float,
                          thresholdMinutes: float = 15.0): seq[ProspectiveIntention] =
  # Récupère les intentions urgentes (proche deadline)
  result = @[]
  let threshold_seconds = thresholdMinutes * 60.0

  if pm.by_status.hasKey(psPending):
    for id in pm.by_status[psPending]:
      if pm.intentions.hasKey(id):
        let intention = pm.intentions[id]
        let time_left = intention.deadline - currentTime
        if time_left > 0 and time_left < threshold_seconds:
          result.add(intention)

  # Tri par temps restant
  result.sort(proc (a, b: ProspectiveIntention): int =
    cmp(a.deadline, b.deadline)
  )

proc toContextString*(pm: ProspectiveMemory, currentTime: float): string =
  # Génère string contextuelle pour LLM
  var parts: seq[string] = @[]

  let urgent = getUrgentIntentions(pm, currentTime, 60.0)  ## 1 heure
  if urgent.len > 0:
    parts.add("[Intentions à venir]:")
    for intent in urgent[0..min(2, urgent.len-1)]:
      let time_left = (intent.deadline - currentTime) / 60.0  ## minutes
      let time_str = if time_left < 60:
        $time_left.int & " min"
      else:
        $(time_left / 60.0).int & " h"
      parts.add("- " & intent.description & " (dans " & time_str & ")")

  return parts.join("\n")

proc getStats*(pm: ProspectiveMemory): JsonNode =
  # Statistiques de la mémoire prospective
  var counts = newJObject()
  for status in ProspectiveStatus:
    if pm.by_status.hasKey(status):
      counts[$status] = %pm.by_status[status].len
    else:
      counts[$status] = %0

  var trigger_counts = newJObject()
  for trigger in ProspectiveTrigger:
    if pm.by_trigger.hasKey(trigger):
      trigger_counts[$trigger] = %pm.by_trigger[trigger].len
    else:
      trigger_counts[$trigger] = %0

  %*{
    "total_intentions": pm.intentions.len,
    "by_status": counts,
    "by_trigger": trigger_counts
  }

proc saveToDisk*(pm: ProspectiveMemory, filepath: string) =
  # Persiste la mémoire prospective
  var intentionsJson = newJArray()

  for id, intent in pm.intentions:
    intentionsJson.add(%*{
      "id": intent.id,
      "description": intent.description,
      "created_at": intent.created_at,
      "target_time": intent.target_time,
      "deadline": intent.deadline,
      "trigger_type": $intent.trigger_type,
      "trigger_condition": intent.trigger_condition,
      "action_type": $intent.action_type,
      "priority": intent.priority,
      "status": $intent.status,
      "retry_count": intent.retry_count
    })

  let data = %*{ "intentions": intentionsJson }
  writeFile(filepath, data.pretty())

proc loadFromDisk*(pm: ProspectiveMemory, filepath: string) =
  # Charge la mémoire prospective
  if not fileExists(filepath): return

  let data = parseFile(filepath)
  if not data.hasKey("intentions"): return

  for j in data["intentions"]:
    let id = j["id"].getStr()
    let desc = j["description"].getStr()
    let triggerTypeStr = j["trigger_type"].getStr()
    let actionTypeStr = j["action_type"].getStr()

    # Conversion enums
    var triggerType = ptTimeBased
    for t in ProspectiveTrigger:
      if $t == triggerTypeStr:
        triggerType = t
        break

    var actionType = ptThink
    for t in PolicyType:
      if $t == actionTypeStr:
        actionType = t
        break

    var intention = addIntention(pm, id, desc, triggerType,
                                 j["target_time"].getFloat(),
                                 j["deadline"].getFloat(),
                                 actionType,
                                 j["priority"].getFloat())

    intention.trigger_condition = j["trigger_condition"].getStr()
    intention.retry_count = j["retry_count"].getInt()

    # Restaurer statut
    let statusStr = j["status"].getStr()
    for s in ProspectiveStatus:
      if $s == statusStr:
        intention.status = s
        break

    pm.intentions[id] = intention
