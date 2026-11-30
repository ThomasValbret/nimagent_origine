# Chapter 51 – M4/M5 : Arrêt d'urgence et apprentissage par renforcement

## 🎓 Guide du débutant

Quand un agent fait une erreur, il a besoin de **s'arrêter** et **d'apprendre**.

| Module | Rôle | Analogie biologique |
|---|---|---|
| **M4** | Arrêt d'urgence | Reflexe de retrait de la main du feu |
| **M5** | Apprentissage | Renforcement synaptique par surprise |

### 51.1. M4 : Le frein cognitif

M4 surveille en temps réel. Si une situation dangereuse est détectée, il arrête l'action en cours.

**Types de déclencheurs** :
- **Surprise** : L'observation ne correspond pas à ce qui était prédit
- **Violation de contrainte** : Une règle interne est enfreinte
- **Risque détecté** : La variable V4 (menace) dépasse le seuil
- **Interruption utilisateur** : Un humain demande d'arrêter
- **Budget dépassé** : Trop de tokens, de temps ou de mémoire consommés
- **Timeout** : L'action prend trop de temps

**Niveaux d'arrêt** :
- `slSoft` : Avertissement — l'agent peut continuer mais doit être prudent
- `slHard` : Arrêt de l'action en cours — l'agent doit réévaluer
- `slCritical` : Arrêt global — l'agent s'arrête complètement

### 51.2. M5 : Apprendre de ses erreurs

M5 utilise l'**erreur de prédiction** (Prediction Error, PE) pour ajuster les valeurs apprises.

```
Prédiction : "Si j'appelle l'outil X, le résultat sera Y"
Réalité    : "Le résultat est Z ≠ Y"
Erreur     : PE = Z - Y
Mise à jour : V(X) ← V(X) + 0.1 × PE
```

Si une action donne un résultat meilleur que prévu, sa valeur augmente. Si pire, elle diminue.

---

## 🔧 Guide du développeur

### Initialiser M4

```nim
import nimagent/harness/m4_stop

var stopModule = initStopM4(
  defaultLevel = slHard,
  surpriseThreshold = 0.95,
  riskThreshold = 0.9
)
```

### Vérifier si arrêt nécessaire

```nim
let (shouldStop, level, reason) = checkStop(
  stopModule, observation, stateVars, currentAction
)
if shouldStop:
  echo "ARRÊT : ", reason, " (niveau : ", level, ")"
```

### Initialiser M5

```nim
import nimagent/harness/m5_learning

var learner = initLearningM5(alpha = 0.1, gamma = 0.95)
```

- `alpha` (α) : Taux d'apprentissage. 0.1 = 10% de l'erreur est intégré.
- `gamma` (γ) : Facteur d'actualisation. 0.95 = valoriser les récompenses futures à 95%.

### Mettre à jour après une action

```nim
let pe = updateStateValue(learner, "state_42", actualReward = 10.0)
echo "Erreur de prédiction : ", pe
```

### Obtenir la valeur apprise

```nim
let value = getStateValue(learner, "state_42")
echo "Valeur de l'état : ", value
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/m4_stop.nim` et `src/harness/m5_learning.nim`)

#### Types M4 (lignes 12–40)

```nim
type
  StopTrigger* = enum
    stSurprise, stConstraintViolation, stRiskDetected,
    stUserInterrupt, stBudgetExceeded, stTimeOut

  StopLevel* = enum
    slSoft, slHard, slCritical

  StopEvent* = object
    trigger*: StopTrigger
    level*: StopLevel
    timestamp*: float
    reason*: string
    context*: JsonNode

  StopM4* = object
    enabled*: bool
    default_level*: StopLevel
    surprise_threshold*: float
    risk_threshold*: float
    last_stop*: StopEvent
    stop_count*: int
    stop_history*: seq[StopEvent]
    on_stop*: proc(event: StopEvent) {.closure.}
```

**Pourquoi `on_stop` est un `proc...{.closure.}` ?** Contrairement à un simple function pointer, une closure capture l'environnement lexical. Cela permet au callback d'accéder à des variables locales du créateur (ex: notifier un dashboard externe).

#### Logique d'arrêt (`checkStop`, ligne 58)

```nim
proc checkStop*(s: var StopM4, obs: Observation,
                vars: StateVariables, action: Action): (bool, StopLevel, string) =
  # 1. Surprise
  if obs.obs_type == otSurprise and obs.salience > s.surprise_threshold:
    let level = if vars.v4_threat_imminent: slCritical else: slHard
    return (true, level, "Surprise détectée: " & $obs.salience)

  # 2. Risque critique
  if vars.v4_threat_imminent or vars.v4_stress_level > s.risk_threshold:
    return (true, slHard, "Régime menace/stress critique")

  # 3. Action marquée dangereuse
  if action.parameters.hasKey("dangerous"):
    if action.parameters["dangerous"].getBool:
      return (true, slCritical, "Action marquée comme dangereuse")

  # 4. Fatigue critique
  if vars.v3_fatigue_level > 0.95:
    return (true, slSoft, "Fatigue critique - pause recommandée")

  return (false, slSoft, "")
```

**Priorité implicite** : L'ordre des vérifications définit la priorité. `slCritical` (étape 3) > `slHard` (étapes 1–2) > `slSoft` (étape 4).

#### Types M5 (lignes 12–44)

```nim
type
  Valence* = enum
    valPositive, valNegative, valNeutral

  ValueEntry* = object
    mean_value*: float
    variance*: float
    last_update*: float
    update_count*: int

  LearningM5* = object
    learning_rate*: float         # α
    discount_factor*: float        # γ
    eligibility_trace*: float     # λ pour TD(λ)
    state_values*: Table[string, ValueEntry]     # V(s)
    action_values*: Table[(int, string), ValueEntry]  # Q(s,a)
    pe_history*: seq[float]
    last_pe*: float
    experience_count*: int
```

**Pourquoi `action_values` utilise `(int, string)` comme clé ?** En Nim, les tuples sont hashables automatiquement. Utiliser `int` pour l'état et `string` pour l'action évite de concaténer en une chaîne unique (ex: `"42:tool_call"`), ce qui est plus rapide et plus type-safe.

#### Mise à jour TD (`updateStateValue`, ligne 69)

```nim
proc updateStateValue*(l: var LearningM5, stateId: string,
                       actualReward: float, nextStateValue: float = 0.0): float =
  var currentV = 0.0
  if l.state_values.hasKey(stateId):
    currentV = l.state_values[stateId].mean_value

  let td_target = actualReward + l.discount_factor * nextStateValue
  let td_error = td_target - currentV
  let newValue = currentV + l.learning_rate * td_error

  l.state_values[stateId] = ValueEntry(
    mean_value: newValue,
    variance: max(0.01, abs(td_error)),
    last_update: epochTime(),
    update_count: if l.state_values.hasKey(stateId):
                    l.state_values[stateId].update_count + 1
                  else: 1
  )
```

**Règle de mise à jour** : C'est l'algorithme **Temporal Difference (TD)**. La formule mathématique est :

```
V(s) ← V(s) + α [r + γ V(s') - V(s)]
```

- `α` : learning rate (0.1)
- `γ` : discount factor (0.95)
- `r + γV(s')` : retour estimé (reward immédiat + valeur future actualisée)
- `V(s)` : valeur actuelle

**Variance comme métrique d'incertitude** : `variance = max(0.01, abs(td_error))`. Si l'erreur de prédiction est grande, la variance est grande → l'agent est incertain sur cette valeur.

### Idées d'amélioration (non implémentées)

1. **M4—M5 pipeline** : Quand M4 déclenche un arrêt, M5 apprend automatiquement que l'état précédent mène à une pénalité forte (résultat de l'arrêt).
2. **Curriculum learning** : M5 commence avec des tâches simples et progresse vers des tâches complexes, comme un humain qui apprend.
3. **Replay buffer** : Stocker les transitions `(s, a, r, s')` dans un buffer et ré-entraîner périodiquement sur des mini-batchs aléatoires (technique DQN).
4. **Double-learning** : Utiliser deux tables de valeur indépendantes pour éviter le sur-optimisme (maximisation biaisée de Q-learning).
5. **Habituation** : Si un stimulus aversif est répété sans conséquence, M4 diminue progressivement son seuil de réponse (comme le réflexe de retrait qui s'habitue).

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 39 (M1–M3), Chapitre 45 (Action Validation), Chapitre 49 (M14 Télémétrie).*