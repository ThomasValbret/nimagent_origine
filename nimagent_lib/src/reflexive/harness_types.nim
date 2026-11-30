##
## Type system for DeepAgentNim Harness
## Mapping M1-M7 primitives + V1-V5 variables + cognitive cycle
##
## Cycle: o_t → M1(Routing) → x_t(M2) → v_t(V*) → M3(Selection) → a_t → M6(Episodic)
##

import std/[json, tables, times]

# =============================================================================
# SECTION 1: STATE VARIABLES V1-V5 (Modulateurs explicites)
# =============================================================================

type
  StateVariables* = object
    ## Variables d'état explicites modulant tout le système
    ## Doivent être calibrables et inspectables (pas cachées dans du texte)

    # V1: Precision / Confidence / Uncertainty
    v1_precision*: float ## 0.0 = incertain, 1.0 = certain
    v1_confidence*: float ## Calibration métacognitive
    v1_uncertainty*: float ## Entropie ou variance estimée

    # V2: Arousal / Vigilance
    v2_arousal*: float ## 0.0 = somnolent, 1.0 = hypervigilant
    v2_vigilance*: float ## Sensibilité aux signaux

    # V3: Cost / Effort / Fatigue
    v3_effort_accumulated*: float ## Coût cumulé
    v3_fatigue_level*: float ## 0.0 = frais, 1.0 = épuisé
    v3_cost_perceived*: float ## Coût subjectif actuel

    # V4: Stress / Threat Regime
    v4_stress_level*: float ## 0.0 = détendu, 1.0 = stressé
    v4_threat_imminent*: bool ## Mode menace activé
    v4_allostatic_load*: float ## Charge allostatique cumulée

    # V5: Urgency / Time Pressure
    v5_urgency*: float ## 0.0 = relax, 1.0 = urgent
    v5_time_pressure*: float ## Contrainte temporelle objective
    v5_deadline_proximity*: float ## 0.0 = loin, 1.0 = imminent

    # Meta-cognitive flags
    llm_consultation_needed*: bool ## M3/M7 demande fallback LLM
    cycle_count*: int ## Compteur de cycles (pour M5 stateId)

proc initStateVariables*(): StateVariables =
  ## Valeurs par défaut neutres
  StateVariables(
    v1_precision: 0.5,
    v1_confidence: 0.5,
    v1_uncertainty: 0.5,
    v2_arousal: 0.3,
    v2_vigilance: 0.5,
    v3_effort_accumulated: 0.0,
    v3_fatigue_level: 0.0,
    v3_cost_perceived: 0.5,
    v4_stress_level: 0.1,
    v4_threat_imminent: false,
    v4_allostatic_load: 0.0,
    v5_urgency: 0.0,
    v5_time_pressure: 0.0,
    v5_deadline_proximity: 0.0,
    llm_consultation_needed: false,
    cycle_count: 0
  )

# =============================================================================
# SECTION 2: OBSERVATIONS o_t (Entrées perceptives)
# =============================================================================

type
  ObservationType* = enum
    otPerceptual,   ## Signal sensoriel brut
    otEvent,        ## Événement détecté
    otSurprise,     ## Prédiction violée (PE forte)
    otStopCue,      ## Signal d'arrêt/inhibition
    otSocial,       ## Signal social (autrui)
    otInteroceptive ## Signal interne (fatigue, etc.)

  Observation* = object
    ## o_t: entrée au cycle cognitif
    timestamp*: float
    obs_type*: ObservationType
    source*: string         ## Origine ("vision", "audio", "internal", etc.)
    content*: JsonNode      ## Charge utile
    salience*: float        ## 0.0 à 1.0, avant pondération V1
    raw_signal*: seq[float] ## Vecteur brut (pour binding)

    # Champs pour encoding spatial et prédiction (M1, M2 stubs)
    position_x*: float32
    position_y*: float32
    actual*: float32       ## Valeur réelle observée
    predicted*: float32    ## Valeur prédite par le modèle

proc initObservation*(obsType: ObservationType, source: string,
                     content: JsonNode): Observation =
  Observation(
    timestamp: epochTime(),
    obs_type: obsType,
    source: source,
    content: content,
    salience: 0.5,
    raw_signal: @[],
    position_x: 0.0,
    position_y: 0.0,
    actual: 0.0,
    predicted: 0.0
  )

# =============================================================================
# SECTION 3: M2 - LATENT STATE x_t (Working Memory Context)
# =============================================================================

type
  CircularBuffer* = object
    ## Buffer circulaire fixe pour activation_history (optimisation)
    ## Évite allocations répétées et shifts O(n)
    data*: array[20, seq[float]] ## 20 pas de temps max
    head*: int ## Position d'écriture (0-19)
    count*: int ## Nombre d'éléments valides (0-20)

proc `[]`*(cb: CircularBuffer, idx: int): seq[float] =
  ## Accès indexé au buffer circulaire
  ## idx: 0 = plus ancien, count-1 = plus récent
  let actualIdx = (cb.head + idx) mod 20
  return cb.data[actualIdx]

type
  LatentState* = object
    ## x_t: état latent basse dimension (M2)
    ## Système dynamique à attracteurs / intégration progressive

    # Activation récurrente (RNN-like)
    activation*: seq[float] ## Vecteur latent (dim réduite, ex: 64-dim)

    # Métadonnées dynamiques
    stability*: float ## 0.0 = instable, 1.0 = attracteur atteint
    integration_time*: float ## Temps depuis initialisation

    # Contexte actif
    current_focus*: string ## Ce qui est "à l'esprit" maintenant
    active_bindings*: Table[string, string] ## Qui-quoi-où-quand en cours

    # Historique récent pour transitions - BUFFER CIRCULAIRE FIXE
    activation_history*: CircularBuffer
    history_head*: int ## Index d'écriture
    history_count*: int ## Nombre d'éléments valides

proc initLatentState*(dim: int = 64): LatentState =
  var act = newSeq[float](dim)
  for i in 0..<dim:
    act[i] = 0.0
  LatentState(
    activation: act,
    stability: 0.0,
    integration_time: 0.0,
    current_focus: "",
    active_bindings: initTable[string, string](),
    activation_history: CircularBuffer(head: 0, count: 0),
    history_head: 0,
    history_count: 0
  )

# =============================================================================
# SECTION 4: POLICY π (Politiques candidates)
# =============================================================================

type
  PolicyType* = enum
    ## Types de politiques fondamentales
    ptObserve,  ## Perception active
    ptThink,    ## Raisonnement interne
    ptAct,      ## Action externe (modifie l'environnement)
    ptRetrieve, ## Récupération mémoire
    ptReplay,   ## Replay interne/simulation
    ptInquire,  ## Demande d'information (épistémique)
    ptPlan,     ## Planification long-horizon (Appliance)
    ptRest,     ## Récupération/inaction
    ptStop      ## Arrêt d'urgence

  Policy* = object
    ## π: politique candidate
    ptype*: PolicyType
    name*: string
    description*: string
    expected_value*: float     ## Valeur attendue (M5)
    expected_cost*: float      ## Coût estimé (V3)
    epistemic_value*: float    ## Gain d'information attendu (amendement)
    probability*: float        ## Suite à compétition M3
    action_template*: JsonNode ## Paramètres de l'action

proc initPolicy*(ptype: PolicyType, name: string): Policy =
  Policy(
    ptype: ptype,
    name: name,
    description: "",
    expected_value: 0.0,
    expected_cost: 0.5,
    epistemic_value: 0.0,
    probability: 0.0,
    action_template: newJObject()
  )

# =============================================================================
# SECTION 5: ACTION a_t (Sélection + Exécution)
# =============================================================================

type
  ActionOutcome* = enum
    aoPending,   ## En attente
    aoExecuting, ## En cours
    aoSuccess,   ## Réussite
    aoFailure,   ## Échec
    aoAborted    ## Annulée (M4)

  Action* = object
    ## a_t: action sélectionnée et exécutée
    timestamp*: float
    tool_name*: string        ## Nom de l'outil appelé
    policy_type*: PolicyType  ## Quelle politique a généré cette action
    parameters*: JsonNode     ## Paramètres concrets

    # Contrôle d'exécution
    outcome*: ActionOutcome
    execution_time*: float    ## Temps réel d'exécution
    stopped*: bool            ## A été interrompue par M4 ?
    stop_reason*: string

    # Feedback
    prediction_error*: float  ## Différence attendu/réel (M5)
    actual_outcome*: JsonNode ## Résultat observé

proc initAction*(toolName: string, policyType: PolicyType, params: JsonNode): Action =
  Action(
    timestamp: epochTime(),
    tool_name: toolName,
    policy_type: policyType,
    parameters: params,
    outcome: aoPending,
    execution_time: 0.0,
    stopped: false,
    stop_reason: "",
    prediction_error: 0.0,
    actual_outcome: newJNull()
  )

# =============================================================================
# SECTION 6: EPISODIC ENTRY E_t (Mémoire épisodique)
# =============================================================================

type
  EpisodicEntry* = object
    ## E_t: entrée épisodique complète
    ## Binding qui-quoi-où-quand-valence

    timestamp*: float
    episode_id*: string

    # Composantes de l'épisode
    o_t*: Observation ## Observation initiale
    x_t*: LatentState ## État latent lors de l'action
    v_t*: StateVariables ## Variables à ce moment
    pi_t*: Policy ## Politique choisie
    a_t*: Action ## Action exécutée

    # Binding relationnel (M6)
    who*: string ## Agent concerné
    what*: string ## Action/objet
    where*: string ## Contexte spatial
    when_field*: float ## Timestamp précis (avoid keyword 'when')
    valence*: float ## -1.0 (négatif) à +1.0 (positif)

    # Replay/Meta
    replay_count*: int ## Combien de fois rejoué
    last_replay*: float ## Dernier replay
    utility_for_planning*: float ## Utilité pour générer rollouts

# =============================================================================
# SECTION 7: CYCLE STATE (État global du harnais)
# =============================================================================

type
  CyclePhase* = enum
    cpPerception,  ## Admission o_t + M1 routing
    cpIntegration, ## M2 x_t update
    cpModulation,  ## V* update + calculs
    cpSelection,   ## M3 compétition
    cpExecution,   ## a_t exécution + M4 brake
    cpLearning,    ## M5 PE + update
    cpEpisodic,    ## M6 binding + store
    cpMeta         ## M7 allocation + reconfig

  HarnessMode* = enum
    hmObserveOnly,  ## Pas d'action, observation seule (M2/M6 passifs)
    hmMixed,        ## Harnais enrichit le contexte, LLM décide
    hmAutonomous,   ## Harnais contrôle entièrement (bypass LLM)
    hmLLMOnly       ## LLM normal, harnais en surveillance

  HarnessState* = object
    ## État complet du cycle cognitif

    # Current cycle
    phase*: CyclePhase
    cycle_count*: int
    start_time*: float

    # Active components
    current_obs*: Observation
    current_latent*: LatentState
    current_vars*: StateVariables
    policy_candidates*: seq[Policy]
    selected_action*: Action
    current_episode*: EpisodicEntry

    # History
    episode_buffer*: seq[EpisodicEntry]
    cycle_times*: seq[float] ## Latences des cycles

proc initHarnessState*(): HarnessState =
  HarnessState(
    phase: cpPerception,
    cycle_count: 0,
    start_time: epochTime(),
    current_obs: Observation(),
    current_latent: initLatentState(),
    current_vars: initStateVariables(),
    policy_candidates: @[],
    selected_action: Action(),
    current_episode: EpisodicEntry(),
    episode_buffer: @[],
    cycle_times: @[]
  )

# =============================================================================
# SECTION 8: M4 STOP EVENT (Imported from m4_stop module)
# =============================================================================
#
# Note: Les types StopEvent, StopTrigger, StopLevel sont définis dans m4_stop.nim
# et ré-exportés via deepagent.nim
