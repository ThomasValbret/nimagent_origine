# Chapter 39 – Advanced Harness — Active Inference Deep Dive

## 🎓 Guide du débutant

L'**inférence active** (Active Inference / Free Energy Principle) est un cadre théorique de l'Intelligence Artificielle inspiré du cerveau humain. Pensez-y comme un robot qui **prédit** le monde, **compare** ses prédictions à la réalité, puis **agit** pour minimiser l'écart.

### 34.1. Analogie intuitive : le thermostat cognitif

Un thermostat classique mesure la température et corrige. Un thermostat cognitif **prédit** la température future, anticipe, et prévient le problème avant qu'il n'arrive.

Dans nimagent, le **harness** est ce thermostat cognitif. Ses 17 modules (M1–M17) surveillent en permanence l'état mental de l'agent et ajustent son comportement.

### 34.2. Le cycle cognitif simplifié

```
        ┌─────────────┐
        │  O_t        │  ← Observation (entrée utilisateur)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M1 Router  │  ← Quelle action prendre ?
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  x_t State  │  ← État caché (M2)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M3 Gate    │  ← Porte de décision (politique)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M4 Stop    │  ← Arrêt d'urgence (sécurité)
        └──────┬──────┘
               ▼
        ┌─────────────┐
        │  M5 Learn   │  ← Apprentissage (erreur de prédiction)
        └─────────────┘
```

### 34.3. Paramètres de configuration

```nim
type
  HarnessConfig* = object
    learningRate*: float       # Vitesse d'apprentissage (0.001 par défaut)
    temperature*: float          # Exploration vs exploitation (1.0 = neutre)
    complexityCost*: float     # Pénalité de complexité (régularisation)
    predictionHorizon*: int    # Combien de pas en avant prédire (5)
```

| Paramètre | Valeur basse | Valeur haute | Effet |
|---|---|---|---|
| `learningRate` | Lent à apprendre | Rapide, risque d'oubli | Vitesse d'adaptation |
| `temperature` | Conservateur, sûr | Créatif, risqué | Balance exploration |
| `complexityCost` | Agent complexe | Agent simple | Régularisation |
| `predictionHorizon` | Réactif | Proactif | Anticipation |

---

## 💻 Référence API

### Types fondamentaux du harness

```nim
type
  HiddenState* = object
    beliefs*: seq[float64]      # Distribution de croyances (probabiliste)
    uncertainty*: seq[float64]  # Incertitude associée (variance)
    precision*: float64          # Confiance globale (1/variance moyenne)

  Observation* = object
    sensory*: JsonNode         # Données sensorielles brutes
    context*: Message          # Contexte conversationnel
    timestamp*: DateTime

  ActionPolicy* = object
    actionId*: string
    expectedFreeEnergy*: float64  # FEE — énergie libre attendue
    probability*: float64
```

### Procédures du cycle

```nim
proc perceive*(m1: PrecisionRouter, obs: Observation): HiddenState
  ## M1 : Transforme une observation en état caché.

proc predict*(m2: StateDynamics, state: HiddenState, steps: int): seq[HiddenState]
  ## M2 : Prédit l'évolution future de l'état.

proc evaluatePolicies*(m3: PolicyGate, predictions: seq[HiddenState]): seq[ActionPolicy]
  ## M3 : Évalue quelles actions minimisent l'énergie libre.

proc act*(m3: PolicyGate, policy: ActionPolicy): ToolCall
  ## Exécute l'action choisie.

proc safetyCheck*(m4: HardStop, action: ToolCall): bool
  ## M4 : Vérifie si l'action est sûre (renvoie false = blocage).

proc learn*(m5: LearningValuation, expected: HiddenState, actual: Observation)
  ## M5 : Met à jour les croyances selon l'erreur de prédiction.
```

---

## 🔬 Expert Corner — Deep Dive

### Implémentation interne — Inférence active (`src/harness/orchestrator.nim`, `m1_router.nim`, `m2_state.nim`, `m3_gate.nim`)

#### M1 : Routeur de gain (`src/harness/m1_router.nim`, lignes 32–76)

```nim
proc computeRouting*(r: var RouterM1, obs: Observation, vars: StateVariables): RoutingWeights =
  let v1 = vars.v1_precision
  let v2 = vars.v2_arousal
  let v5 = vars.v5_urgency

  # Gain perceptuel : modulé par V1 mais boosté par urgence
  let baseGain = v1
  let urgencyBoost = v5 * 0.3          # Jusqu'à +30% si urgent
  let arousalMod = 0.8 + (v2 * 0.4)    # 0.8–1.2 selon éveil

  result.perceptual_gain = min(1.0, (baseGain + urgencyBoost) * arousalMod)

  # Pondération erreur de prédiction : V1 bas = on apprend davantage
  result.pe_weight = 1.0 - (v1 * 0.5)  # 0.5–1.0

  # Biais politiques : V1 haut = exploitation plutôt qu'exploration
  result.policy_bias = v1

  # Seuil décisionnel : urgent = décision rapide, fatigué = prudence
  let urgencyFactor = 1.0 - (v5 * 0.5)
  let fatigueFactor = 0.7 + (vars.v3_fatigue_level * 0.6)
  result.decision_threshold = 0.5 * urgencyFactor * fatigueFactor
```

**Modélisation multiplicative** :  
M1 est un contrôleur de **gain** qui modulerait la transmission de signaux. Formule clé : `decision_threshold = 0.5 × (1 - 0.5×urgence) × (0.7 + 0.6×fatigue)`.  
- `urgence = 1.0` → seuil = 0.25 (décision rapide, risque d'erreur)  
- `fatigue = 1.0` → seuil = 0.65 (prudence excessive)
- `urgence = 0, fatigue = 0` → seuil = 0.5 (normal)

#### M2 : Réservoir écho (`src/harness/m2_state.nim`, lignes 25–82)

```nim
type
  StateM2* = object
    latent*: LatentState
    reservoir_size*: int           ## Dimension (ex: 64)
    leak_rate*: float              ## Taux de fuite (0–1)
    spectral_radius*: float        ## Rayon spectral (stabilité)
    w_in*: seq[seq[float]]         ## Poids entrée
    w_res*: seq[seq[float]]       ## Poids récurrents
    internal_activation*: seq[float]

proc initStateM2*(dim: int = 64, leak: float = 0.3, spectral: float = 0.95): StateM2 =
  var wIn = newSeq[seq[float]](dim)
  var wRes = newSeq[seq[float]](dim)
  for i in 0..<dim:
    wIn[i] = newSeq[float](dim)
    wRes[i] = newSeq[float](dim)
    for j in 0..<dim:
      wIn[i][j] = rand(1.0) - 0.5
      wRes[i][j] = (rand(1.0) - 0.5) / sqrt(dim.float)

  # Normalisation spectrale approximative
  for i in 0..<dim:
    for j in 0..<dim:
      wRes[i][j] *= spectral / 0.5
```

**Pourquoi un réservoir écho (ESN) ?**  
L'ESN est un type de RNN (réseau récurrent) où seuls les poids de lecture (`w_out`) sont entraînés. Les poids internes (`w_in`, `w_res`) sont fixés aléatoires avec `spectral_radius < 1` pour garantir la stabilité (propriété du réservoir contractant). C'est une approximation de la dynamique cérébrale sans coût d'entraînement cher.

**La normalisation spectrale** garantit que la norme des valeurs propres de `w_res` est < 1.0. Sans cela, l'état interne exploserait (`x ← W·x` → boucle infinie).

#### M3 : Compétition de politiques (`src/harness/m3_gate.nim`, lignes 27–72)

```nim
type
  CompetitionMethod* = enum
    cmWinnerTakeAll,    ## Max value wins (Basal Ganglia-like)
    cmSoftmax,          ## Distribution de probabilité
    cmEpsilonGreedy     ## Exploration aléatoire

  GateState* = enum
    gsOpen, gsClosed, gsGated

  PolicyGateM3* = object
    policies*: seq[Policy]
    selected_policy*: Policy
    competition_method*: CompetitionMethod
    temperature*: float
    epsilon*: float
    write_enable*: GateState
    write_threshold*: float
    repetition_counter*: Table[string, int]

proc computeValues*(gate: var PolicyGateM3, v1, v3, v5: float) =
  for i in 0..<gate.policies.len:
    var p = gate.policies[i]
    # Valeur = base×V1_precision - fatigue_cost×V3 + urgency_boost×V5
    p.value = p.base_value * v1 -
              p.fatigue_cost * v3 +
              p.urgency_bonus * v5
```

**Analogie biologique** : `cmWinnerTakeAll` mime le ganglion basal : les politiques s'affrontent, une seule gagne. C'est **gourmand** (pas de distribution de probabilité) mais **rapide** et **inspectable** (on sait exactement pourquoi une politique a gagné).

### Idées d'amélioration (non implémentées)

1. **Apprentissage du réservoir** : Actuellement `w_in` et `w_res` sont figés. Entraîner `w_res` par gradient descent (RTRL, BPTT) pourrait améliorer la prédiction sur des séquences complexes.

2. **Attention neuronale dans M2** : Ajouter un mécanisme d'attention pour que le réservoir se focalise sur des dimensions spécifiques de l'observation — équivalent à un « zoom » cognitif.

3. **Curiosity engine** : Modifier M1 pour que `pe_weight` augmente quand l'erreur de prédiction est surprenante (bonus de curiosité), encourageant l'exploration.

4. **Méta-apprentissage du learning rate** : Le M5 pourrait ajuster dynamiquement son `adaptation_rate` selon la volatilité récente de l'environnement.

5. **Inférence active multi-agents** : Plusieurs agents partagent un `StateVariables` commun — la précision V1 d'un agent influence la routing des autres.


---

*Voir aussi : Chapitre 36 (Harness), Chapitre 37 (Semantic Pointers), Chapitre 40 (Swarm Patterns).*
