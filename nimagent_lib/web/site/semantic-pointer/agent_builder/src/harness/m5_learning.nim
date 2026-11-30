##
## M5: Prediction-Error-Based Learning and Valuation
##
## Responsabilité: mise à jour par erreur de prédiction (PE)
## - Apprentissage des valeurs/préférences
## - Signaux RPE (Reward Prediction Error)
## - Séparation reward vs threat
##
## Contrainte NON déléguable à LLM:
## - Doit fournir règle d'update stable liée à PE quantifié
## - Pas de "j'ai appris" narratif
##

import std/[math, tables, json, times, strutils]
import harness_types

type
  Valence* = enum
    valPositive, ## Récompense
    valNegative, ## Menace/punition
    valNeutral   ## Sans valence

  ValueEntry* = object
    ## Valeur apprise pour un état/action
    mean_value*: float  ## Valeur moyenne (V)
    variance*: float    ## Incertitude sur la valeur
    last_update*: float ## Timestamp
    update_count*: int  ## Nombre de mises à jour

  LearningM5* = object
    ## M5: Module d'apprentissage RL
    learning_rate*: float                    ## Alpha
    discount_factor*: float                  ## Gamma
    eligibility_trace*: float                ## Pour TD(λ)

    # Tables de valeur
    state_values*: Table[string, ValueEntry] ## V(s)
    action_values*: Table[(int, string),
        ValueEntry]                          ## Q(s,a) - int key avoids string conversion

    # Historique PE
    pe_history*: seq[float]
    last_pe*: float

    # Compteur d'expérience
    experience_count*: int

proc initLearningM5*(alpha: float = 0.1,
                     gamma: float = 0.95): LearningM5 =
  ## Initialise M5
  LearningM5(
    learning_rate: alpha,
    discount_factor: gamma,
    eligibility_trace: 0.0,
    state_values: initTable[string, ValueEntry](),
    action_values: initTable[(int, string), ValueEntry](),
    pe_history: @[],
    last_pe: 0.0,
    experience_count: 0
  )

proc computePredictionError*(l: LearningM5,
                           predicted: float,
                           actual: float): float =
  ## Calcule l'erreur de prédiction
  ## PE = actual - predicted
  result = actual - predicted

proc updateStateValue*(l: var LearningM5,
                      stateId: string,
                      actualReward: float,
                      nextStateValue: float = 0.0): float =
  ## Mise à jour TD: V(s) ← V(s) + α * [r + γV(s') - V(s)]

  # Récupère ou initialise valeur courante
  var currentV = 0.0
  if l.state_values.hasKey(stateId):
    currentV = l.state_values[stateId].mean_value

  # Calcul PE (TD error)
  let td_target = actualReward + l.discount_factor * nextStateValue
  let td_error = td_target - currentV

  # Update
  let newValue = currentV + l.learning_rate * td_error

  let entry = ValueEntry(
    mean_value: newValue,
    variance: max(0.01, abs(td_error)), # Variance ~ erreur
    last_update: epochTime(),
    update_count: if l.state_values.hasKey(stateId): l.state_values[
        stateId].update_count + 1 else: 1
  )

  l.state_values[stateId] = entry

  # Historique
  l.pe_history.add(td_error)
  if l.pe_history.len > 1000:
    l.pe_history.delete(0)
  l.last_pe = td_error
  l.experience_count += 1

  result = td_error

proc updateActionValue*(l: var LearningM5,
                        stateId: int,
                        actionId: string,
                        reward: float,
                        nextStateValue: float = 0.0): float =
  ## Mise à jour Q-learning: Q(s,a) ← Q(s,a) + α * [r + γV(s') - Q(s,a)]

  let key = (stateId, actionId)
  var currentQ = 0.0
  if l.action_values.hasKey(key):
    currentQ = l.action_values[key].mean_value

  let td_target = reward + l.discount_factor * nextStateValue
  let td_error = td_target - currentQ

  let newQ = currentQ + l.learning_rate * td_error

  let entry = ValueEntry(
    mean_value: newQ,
    variance: max(0.01, abs(td_error)),
    last_update: epochTime(),
    update_count: if l.action_values.hasKey(key): l.action_values[
        key].update_count + 1 else: 1
  )

  l.action_values[key] = entry
  result = td_error

proc getStateValue*(l: LearningM5, stateId: string): float =
  ## Retourne valeur apprise d'un état
  if l.state_values.hasKey(stateId):
    result = l.state_values[stateId].mean_value
  else:
    result = 0.0 # Valeur neutre par défaut

proc getActionValue*(l: LearningM5, stateId: int, actionId: string): float =
  ## Retourne Q-value
  let key = (stateId, actionId)
  if l.action_values.hasKey(key):
    result = l.action_values[key].mean_value
  else:
    result = 0.0

proc decayLearningRate*(l: var LearningM5, decay: float = 0.999) =
  ## Décroissance du learning rate (annealing)
  l.learning_rate *= decay
  if l.learning_rate < 0.001:
    l.learning_rate = 0.001

proc getLearningStats*(l: LearningM5): JsonNode =
  ## Stats pour monitoring
  var sumPE = 0.0
  var sumAbsPE = 0.0
  for pe in l.pe_history:
    sumPE += pe
    sumAbsPE += abs(pe)

  let meanPE = if l.pe_history.len > 0: sumPE / l.pe_history.len.float else: 0.0
  let meanAbsPE = if l.pe_history.len > 0: sumAbsPE /
      l.pe_history.len.float else: 0.0

  result = %*{
    "learning_rate": l.learning_rate,
    "experience_count": l.experience_count,
    "state_values_count": l.state_values.len,
    "action_values_count": l.action_values.len,
    "mean_pe": meanPE,
    "mean_abs_pe": meanAbsPE,
    "last_pe": l.last_pe
  }

proc saveLearning*(l: LearningM5, filepath: string) =
  ## Sauvegarde les poids d'apprentissage dans un fichier JSON
  var stateNode = newJObject()
  for k, v in l.state_values:
    stateNode[k] = %*{"mean_value": v.mean_value, "variance": v.variance, "last_update": v.last_update, "update_count": v.update_count}
    
  var actionNode = newJObject()
  for k, v in l.action_values:
    let keyStr = $k[0] & "|" & k[1]
    actionNode[keyStr] = %*{"mean_value": v.mean_value, "variance": v.variance, "last_update": v.last_update, "update_count": v.update_count}

  let finalJson = %*{
    "learning_rate": l.learning_rate,
    "discount_factor": l.discount_factor,
    "experience_count": l.experience_count,
    "state_values": stateNode,
    "action_values": actionNode
  }
  writeFile(filepath, $finalJson)

proc loadLearning*(filepath: string): LearningM5 =
  ## Charge les poids d'apprentissage depuis un fichier JSON
  result = initLearningM5()
  try:
    let content = readFile(filepath)
    let j = parseJson(content)
    if j.hasKey("learning_rate"): result.learning_rate = j["learning_rate"].getFloat()
    if j.hasKey("discount_factor"): result.discount_factor = j["discount_factor"].getFloat()
    if j.hasKey("experience_count"): result.experience_count = j["experience_count"].getInt()
    
    if j.hasKey("state_values"):
      for k, v in j["state_values"]:
        result.state_values[k] = ValueEntry(
          mean_value: v["mean_value"].getFloat(),
          variance: v["variance"].getFloat(),
          last_update: v["last_update"].getFloat(),
          update_count: v["update_count"].getInt()
        )
        
    if j.hasKey("action_values"):
      for k, v in j["action_values"]:
        let parts = k.split("|")
        if parts.len == 2:
          let stateId = parseInt(parts[0])
          let actionId = parts[1]
          result.action_values[(stateId, actionId)] = ValueEntry(
            mean_value: v["mean_value"].getFloat(),
            variance: v["variance"].getFloat(),
            last_update: v["last_update"].getFloat(),
            update_count: v["update_count"].getInt()
          )
  except CatchableError as e:
    echo "[Harness M5] Nouveau départ : fichier d'apprentissage introuvable ou invalide (" & e.msg & ")"

