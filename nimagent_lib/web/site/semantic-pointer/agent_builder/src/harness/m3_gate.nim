##
## M3: Gating and Policy Competition
##
## Responsabilité: sélection explicite de politique par cycle + contrôle write-enable
## - Compétition entre politiques candidates (π_candidates)
## - Sélection winner-take-all ou softmax
## - Gating de l'écriture en WM (write_enable)
## - Suppression des alternatives (inhibition de retour)
##
## Contrainte NON déléguable à LLM:
## - Doit garantir compétition explicite inspectable
## - Pas de "choix" par génération texte
## - Contrôle strict write vs read
##

import std/[math, tables, json, random]
import harness_types
import m1_router  ## Pour RoutingWeights

type
  CompetitionMethod* = enum
    cmWinnerTakeAll,    ## Max value wins (BG-like)
    cmSoftmax,          ## Distribution de probabilité
    cmEpsilonGreedy    ## Exploration aléatoire

  GateState* = enum
    gsOpen,             ## Écriture autorisée
    gsClosed,           ## Écriture bloquée (hold)
    gsGated             ## Modulé par variables

  PolicyGateM3* = object
    ## M3: Arbitre de politiques + gating
    policies*: seq[Policy]           ## Candidates π
    selected_policy*: Policy         ## Dernier choix
    selection_history*: seq[Policy]  ## Historique
    
    # Paramètres de compétition
    competition_method*: CompetitionMethod
    temperature*: float              ## Pour softmax
    epsilon*: float                  ## Pour epsilon-greedy
    
    # Gating
    write_enable*: GateState         ## État du gate
    write_threshold*: float         ## Seuil pour ouverture
    
    # Inhibition
    last_suppressed*: seq[Policy]    ## Politiques non choisies
    repetition_counter*: Table[string, int]  ## Éviter répétition

proc initPolicyGateM3*(compMethod: CompetitionMethod = cmWinnerTakeAll,
                       temp: float = 1.0,
                       epsilon: float = 0.1): PolicyGateM3 =
  ## Initialise M3
  PolicyGateM3(
    policies: @[],
    selected_policy: Policy(),
    selection_history: @[],
    competition_method: compMethod,
    temperature: temp,
    epsilon: epsilon,
    write_enable: gsGated,
    write_threshold: 0.5,
    last_suppressed: @[],
    repetition_counter: initTable[string, int]()
  )

proc setPolicies*(gate: var PolicyGateM3, policies: seq[Policy]) =
  ## Définit les politiques candidates pour ce cycle
  gate.policies = policies
  gate.last_suppressed = @[]

proc computeValues*(gate: var PolicyGateM3, 
                    v1: float, v3: float, v5: float) =
  ## Calcule les valeurs attendues pour chaque politique
  ## en intégrant les variables V1-V3-V5
  
  for i in 0..<gate.policies.len:
    var p = gate.policies[i]
    
    # Valeur de base
    var value = p.expected_value
    
    # Modulation V1 (précision): incertain = exploration ↑
    let exploration_bonus = (1.0 - v1) * 0.2
    if p.ptype in [ptObserve, ptInquire]:
      value += exploration_bonus
    
    # Modulation V3 (fatigue/effort): coût ↓ si fatigué
    let effort_discount = (1.0 - v3) * p.expected_cost
    value -= effort_discount
    
    # Modulation V5 (urgence): action rapide ↑
    if v5 > 0.7 and p.ptype == ptAct:
      value += 0.3  # Bonus action sous pression
    
    # Pénalité répétition
    if gate.repetition_counter.hasKey(p.name):
      let count = gate.repetition_counter[p.name]
      value -= count.float * 0.1  # -0.1 par répétition
    
    p.expected_value = value
    gate.policies[i] = p

proc selectPolicy*(gate: var PolicyGateM3, 
                   vars: StateVariables): Policy =
  ## Sélectionne une politique par compétition
  ## Retourne la politique gagnante
  
  if gate.policies.len == 0:
    return Policy(ptype: ptObserve, name: "default_observe")
  
  # Calcul des valeurs
  gate.computeValues(vars.v1_precision, vars.v3_fatigue_level, vars.v5_urgency)
  
  var selected: Policy
  var selected_idx = 0
  
  case gate.competition_method:
  of cmWinnerTakeAll:
    # Argmax
    var max_val = -Inf
    for i in 0..<gate.policies.len:
      if gate.policies[i].expected_value > max_val:
        max_val = gate.policies[i].expected_value
        selected = gate.policies[i]
        selected_idx = i
    
  of cmSoftmax:
    # Distribution softmax
    var exp_sum = 0.0
    var exp_vals = newSeq[float](gate.policies.len)
    
    for i in 0..<gate.policies.len:
      exp_vals[i] = exp(gate.policies[i].expected_value / gate.temperature)
      exp_sum += exp_vals[i]
    
    # Sélection par probabilité cumulative
    let r = rand(1.0)
    var cumsum = 0.0
    for i in 0..<gate.policies.len:
      cumsum += exp_vals[i] / exp_sum
      if r <= cumsum:
        selected = gate.policies[i]
        selected_idx = i
        break
    
  of cmEpsilonGreedy:
    # ε-greedy: exploration aléatoire
    if rand(1.0) < gate.epsilon:
      # Exploration: choix aléatoire
      selected_idx = rand(gate.policies.len - 1)
      selected = gate.policies[selected_idx]
    else:
      # Exploitation: meilleur
      var max_val = -Inf
      for i in 0..<gate.policies.len:
        if gate.policies[i].expected_value > max_val:
          max_val = gate.policies[i].expected_value
          selected = gate.policies[i]
          selected_idx = i
  
  # Mémoriser les non-choisis (inhibition)
  gate.last_suppressed = @[]
  for i in 0..<gate.policies.len:
    if i != selected_idx:
      gate.last_suppressed.add(gate.policies[i])
  
  # Mettre à jour historique
  gate.selected_policy = selected
  gate.selection_history.add(selected)
  if gate.selection_history.len > 50:
    gate.selection_history.delete(0)
  
  # Compteur de répétition
  if gate.repetition_counter.hasKey(selected.name):
    gate.repetition_counter[selected.name] += 1
  else:
    gate.repetition_counter[selected.name] = 1
  
  result = selected

proc shouldWrite*(gate: PolicyGateM3, 
                  weights: RoutingWeights,
                  vars: StateVariables): bool =
  ## Décision de write-enable (gating de WM)
  ## Vrai si écriture autorisée
  
  case gate.write_enable:
  of gsOpen:
    return true
  of gsClosed:
    return false
  of gsGated:
    # Modulé par M1 (weights) et variables
    let write_prob = weights.write_enable_gain
    
    # V4 menace = écriture conservatrice
    if vars.v4_threat_imminent:
      return write_prob > gate.write_threshold * 1.5
    
    # V2 arousal bas = écriture plus facile (flow)
    if vars.v2_arousal < 0.3:
      return write_prob > gate.write_threshold * 0.8
    
    return write_prob > gate.write_threshold

proc getAction*(gate: PolicyGateM3, 
                policy: Policy,
                context: JsonNode): Action =
  ## Génère une action à partir de la politique sélectionnée
  ## Template d'action avec paramètres
  
  let params = if policy.action_template.isNil: newJObject() 
               else: policy.action_template.copy()
  
  result = initAction(policy.name, policy.ptype, params)

proc inhibitReturn*(gate: var PolicyGateM3, suppressed: Policy) =
  ## Inhibition de retour: empêche la politique désélectionnée
  ## de revenir immédiatement (suppression competitive)
  if gate.repetition_counter.hasKey(suppressed.name):
    gate.repetition_counter[suppressed.name] += 3  # Pénalité forte

proc getCompetitionStats*(gate: PolicyGateM3): JsonNode =
  ## Statistiques de compétition pour monitoring
  result = %*{
    "policies_candidate": gate.policies.len,
    "last_selected": gate.selected_policy.name,
    "suppressed_count": gate.last_suppressed.len,
    "history_length": gate.selection_history.len,
    "write_state": $gate.write_enable,
    "repetition_map": gate.repetition_counter
  }
