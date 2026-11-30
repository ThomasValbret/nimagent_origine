## Chapitre 36 — Le Harness : architecture cognitive artificielle

> *Le Harness n'est pas un outil. C'est un cerveau artificiel — avec ses émotions, ses reflexes, et sa méta-cognition.*

Ce chapitre présente les **grands principes** du Harness, ses fonctions principales, son implémentation, la façon de le tester, et des pistes d'amélioration. Contrairement aux chapitres précédents, il n'est **pas exhaustif** sur chaque fonction — le Harness contient 37 modules et 6000+ lignes. L'objectif est de **faire comprendre** l'architecture et de donner les clés pour l'explorer.

## 31.1 — Qu'est-ce que le Harness ?

Le Harness est un **cycle cognitif artificiel** inspiré de la neurosciences computationnelle (Friston, 2010 — Active Inference ; Eliasmith, 2013 — Neural Engineering Framework). Il modélise la cognition comme un cycle continu :

```
Observation → Routing → État latent → Modulation → Sélection → Action → Apprentissage → Mémoire
```

Ce n'est pas un simple agent LLM. C'est un **méta-système** qui peut envelopper un agent LLM et lui ajouter :
- **Des émotions** (stress, fatigue, urgence via V1-V5)
- **Des reflexes** (hard stop automatique via M4)
- **Une mémoire épisodique** (qui/quoi/où/quand/valence via M6)
- **Une méta-cognition** (exploration/exploitation/repos via M7)
- **Des pointeurs sémantiques** (représentation vectorielle via M16)

## 31.2 — Le cycle cognitif M1-M7

### Vue d'ensemble

```
                    ┌─────────────────────────────────────────┐
                    │         CYCLE COGNITIF M1-M7             │
                    │                                         │
  o_t ──────────────▶ M1: Router ────▶ x_t (M2: État)        │
  (observation)     (filtrage)        (working memory)         │
                                          │                   │
                                          ▼                   │
                                     V* (V1-V5)                │
                                     (modulation)              │
                                          │                   │
                                          ▼                   │
                                    M3: Gate                  │
                                    (sélection)               │
                                          │                   │
                                          ▼                   │
                     ┌─── M4: Stop ──────▶ a_t (action)       │
                     │   (frein)            │                  │
                     │                      ▼                  │
                     │                M5: Learning            │
                     │                (prediction error)       │
                     │                      │                  │
                     │                      ▼                  │
                     │                M6: Épisodique           │
                     │                (mémoire)                │
                     │                      │                  │
                     │                      ▼                  │
                     │                M7: Méta-contrôle         │
                     │                (allocation)              │
                     │                      │                  │
                     └──────────────────────┘                  │
                    └─────────────────────────────────────────┘
```

### Chaque module en bref

| Module | Rôle | Principe | Analogue neuro |
|--------|------|---------|---------------|
| **M1** | Router | Filtre les observations par saillance | Thalamus (filtrage sensoriel) |
| **M2** | État latent | Intègre en working memory | Cortex préfrontal (intégration) |
| **M3** | Gate | Compétition entre politiques | Ganglions de la base (sélection) |
| **M4** | Stop | Frein d'urgence | Substance noire / STN (inhibition) |
| **M5** | Apprentissage | Prediction error, mise à jour | Dopamine (signal de récompense) |
| **M6** | Épisodique | Stockage who/what/where/when | Hippocampe (mémoire épisodique) |
| **M7** | Méta | Explore/exploit/rest | Cortex cingulaire antérieur |

## 31.3 — Les variables d'état V1-V5

Le coeur du Harness est un ensemble de **5 variables qui modulent tout le système** :

### V1 : Precision / Confidence / Uncertainty
```
V1_precision    : 0.0 (incertain) → 1.0 (certain)
V1_confidence   : Calibration métacognitive
V1_uncertainty  : Entropie estimée
```
**Effet** : Quand V1_precision est bas, le système est dans un régime "exploratoire" (cherche plus d'information). Quand il est haut, régime "exploitatoire" (utilise ce qu'il sait).

### V2 : Arousal / Vigilance
```
V2_arousal  : 0.0 (somnolent) → 1.0 (hypervigilant)
V2_vigilance : Sensibilité aux signaux
```
**Effet** : Arousal élevé → réponses rapides, attention étroite. Faible → réponses lentes, attention large.

### V3 : Cost / Effort / Fatigue
```
V3_effort_accumulated : Coût cumulé des actions
V3_fatigue_level      : 0.0 (frais) → 1.0 (épuisé)
V3_cost_perceived     : Coût subjectif actuel
```
**Effet** : Fatigue élevée → biais vers les actions peu coûteuses. Le système "se repose" naturellement.

### V4 : Stress / Threat
```
V4_stress_level    : 0.0 (détendu) → 1.0 (stressé)
V4_threat_imminent : bool (mode menace)
V4_allostatic_load : Charge cumulée
```
**Effet** : Menace imminente → M4 plus sensible (arrêts fréquents). Les politiques "risk-averse" sont favorisées.

### V5 : Urgency / Time Pressure
```
V5_urgency          : 0.0 (relax) → 1.0 (urgent)
V5_time_pressure    : Contrainte objective
V5_deadline_proximity : 0.0 (loin) → 1.0 (imminent)
```
**Effet** : Urgence haute → les politiques rapides sont favorisées. La profondeur de raisonnement diminue.

### Visualisation du régime

```
                        V1_high (certain)
                             │
           V3_low            │           V3_high
        (repos énergétique)  │      (économie d'effort)
                             │
    V2_low ◄──────────────  V1  ──────────────► V2_high
   (attention large)         │            (attention étroite)
                             │
           V4_low            │           V4_high
        (détendu/flexible)   │      (stressé/rigide)
                             │
                        V1_low (incertain)
```

## 31.4 — Le cycle en détail : executeCycle()

La fonction principale est `executeCycle()` dans l'orchestrateur. Elle exécute 7 phases dans l'ordre :

### Phase 1 : M1 Router
```nim
let weights = h.m1_router.computeRouting(obs, h.current_vars)
if not h.m1_router.shouldAdmit(weights, obs):
  return (Action(), true)  # Signal rejeté — pas assez saillant
```
**Principe** : Toute observation n'est pas digne d'attention. M1 calcule un poids de saillance. Si le poids est en dessous du seuil (modulé par V1_precision), l'observation est rejetée.

### Phase 2 : M2 State Update
```nim
h.m2_state.activate(inputVec, obs.salience, h.current_vars.v1_precision)
```
**Principe** : M2 maintient un **état latent** — un vecteur de dimension réduite (défaut: 64) qui représente le "contexte actif". C'est un système dynamique à attracteurs : l'état converge vers des configurations stables. L'implementation utilise un **reservoir computing** (type Echo State Network) : une matrice de poids aléatoires qui projette l'input dans un espace de plus haute dimension.

### Phase 3 : M3 Gate (Policy Selection)
```nim
h.m3_gate.setPolicies(available_policies)
let selected = h.m3_gate.selectPolicy(h.current_vars)
var action = h.m3_gate.getAction(selected, newJObject())
```
**Principe** : Plusieurs politiques candidates (Observer, Agir, Penser, Récupérer, Demander, etc.) sont en compétition. La sélection dépend des variables V1-V5 : en mode stressé, on privilégie les actions rapides ; en mode incertain, on privilégie l'observation.

### Phase 4 : M4 Hard Stop
```nim
let (should_stop, stop_level, stop_reason) = h.m4_stop.checkStop(obs, h.current_vars, action)
if should_stop:
  if stop_level == slCritical:
    return (action, false)  # HALT global
```
**Principe** : M4 est le **frein d'urgence**. Il vérifie 3 niveaux :
- `slWarning` : Ralentir, baisser l'arousal
- `slSoft` : Annuler l'action courante, remplacer par repos
- `slCritical` : Arrêt global du système

Les déclencheurs : stress extrême, fatigue > seuil, menace imminente, contradiction détectée.

### Phase 5 : M5 Learning
```nim
let pe = h.m5_learning.updateActionValue(stateIdInt, actionId, actualReward)
```
**Principe** : **Prediction Error** — la différence entre la récompense attendue et la récompense observée. C'est le signal d'apprentissage du système, analogue au signal dopaminergique. Si l'action produit mieux que prévu → PE positif → renforcement. Si moins bien → PE négatif → inhibition.

### Phase 6 : Création épisodique
```nim
let episode = EpisodicEntry(
  timestamp: now,
  o_t: obs, x_t: h.m2_state.latent, v_t: h.current_vars,
  pi_t: selected, a_t: action,
  who: "agent", what: $selected.ptype, where: "harness",
  when_field: now,
  valence: if action.stopped: -1.0 else: 0.5
)
```
**Principe** : Chaque cycle crée un "souvenir" complet — l'observation, l'état, les variables, la politique, l'action, et le binding relationnel (qui/quoi/où/quand/valence). Cet épisode sera la matière première de M6 (mémoire épisodique).

### Phase 7 : M7 Méta-contrôle
```nim
h.m7_meta.effort_spent += 1.0
if h.m5_learning.getActionValue(...) > 0.5:
  h.m7_meta.current_mode = "exploit"
else:
  h.m7_meta.current_mode = "explore"
if h.m7_meta.effort_spent > h.m7_meta.effort_budget * 0.8:
  h.m7_meta.current_mode = "rest"
```
**Principe** : Le méta-contrôle ajuste le régime global. Trois modes :
- `explore` : L'agent cherche de l'information, prend des risques
- `exploit` : L'agent utilise ce qu'il a appris, est conservateur
- `rest` : L'agent est fatigué, exécute le minimum

## 31.5 — Les types de données du Harness

### Observation (o_t)
```
{timestamp, obs_type, source, content, salience, raw_signal}
```
6 types : Perceptual, Event, Surprise, StopCue, Social, Interoceptive

### LatentState (x_t)
```
{activation[64], stability, integration_time, current_focus,
 active_bindings, activation_history[CircularBuffer]}
```
Le vecteur `activation` est la "representation interne" du contexte. `CircularBuffer` est un buffer fixe de 20 pas de temps — optimisation qui évite les allocations.

### Policy (π)
```
{ptype, name, description, expected_value, expected_cost,
 epistemic_value, probability, action_template}
```
8 types de politiques : Observe, Think, Act, Retrieve, Replay, Inquire, Rest, Stop

### Action (a_t)
```
{timestamp, policy_type, parameters, outcome, execution_time,
 stopped, stop_reason, prediction_error, actual_outcome}
```
5 outcomes : Pending, Executing, Success, Failure, Aborted

### EpisodicEntry (E_t)
```
{timestamp, episode_id, o_t, x_t, v_t, pi_t, a_t,
 who, what, where, when_field, valence,
 replay_count, last_replay, utility_for_planning}
```
C'est le "souvenir" complet — tout ce qui était actif au moment de l'action.

## 31.6 — Intégration Harness + Agent SDK

Le Harness et l'Agent SDK (agent.nim) sont deux couches complémentaires :

```
┌────────────────────────────────────────────┐
│              Application                    │
│                                             │
│    ┌─────────┐        ┌──────────┐          │
│    │  Agent   │        │ Harness  │          │
│    │  (SDK)   │        │ (M1-M7)  │          │
│    │ LLM+Outils│       │ V1-V5    │          │
│    └────┬─────┘        └────┬─────┘         │
│         │                   │                │
│    ┌────▼─────────────────────▼─────┐        │
│    │         Orchestrateur          │        │
│    │  harness.observe → executeCycle│        │
│    │  → V* modulation → M3 select   │        │
│    │  → agent.run (si policy=Act)    │        │
│    └────────────────────────────────┘        │
└────────────────────────────────────────────┘
```

**Stratégie d'intégration** :
1. Le Harness reçoit les observations (entrées utilisateur, événements système)
2. Le cycle M1-M7 décide *quoi faire* (observer, agir, penser, etc.)
3. Si la politique est `Act`, l'Agent SDK (LLM + outils) est appelé
4. Le résultat de l'agent retourne au Harness pour évaluation (M5) et stockage (M6)

## 31.7 — Tester le Harness

### Test basique : `when isMainModule`

Le fichier `orchestrator.nim` contient un test intégré qui simule 5 cycles :

```bash
cd src
nim r harness/orchestrator.nim
```

```
=== DeepAgentNim Harness ===
Initializing orchestrator...
✓ M1-M7 modules loaded

--- Running 5 cognitive cycles ---

Cycle 1:
  Observation: otPerceptual (salience: 0.3)
  Selected: ptAct (stopped: false)
  V1 precision: 0.5
  M2 stability: 0.0

Cycle 2:
  Observation: otEvent (salience: 0.45)
  ...
```

### Tests unitaires par module

```nim
import unittest
import nimagent/harness/[harness_types, m1_router, m4_stop]

suite "M1 Router":
  test "Low salience is rejected":
    var router = initRouterM1()
    let obs = initObservation(otPerceptual, "test", %*{"data": 0})
    obs.salience = 0.05  # Très basse saillance
    let vars = initStateVariables()
    vars.v1_precision = 0.5
    let weights = router.computeRouting(obs, vars)
    check not router.shouldAdmit(weights, obs)

  test "High salience is admitted":
    var router = initRouterM1()
    let obs = initObservation(otSurprise, "test", %*{"data": 1})
    obs.salience = 0.9
    let vars = initStateVariables()
    vars.v1_precision = 0.8
    let weights = router.computeRouting(obs, vars)
    check router.shouldAdmit(weights, obs)

suite "M4 Stop":
  test "Critical stress triggers halt":
    var stop = initStopM4()
    let vars = initStateVariables()
    vars.v4_stress_level = 0.99
    vars.v4_threat_imminent = true
    let obs = initObservation(otSurprise, "test", %*{})
    let action = initAction(ptAct, %*{})
    let (should_stop, level, reason) = stop.checkStop(obs, vars, action)
    check should_stop
    check level == slCritical

  test "Normal state does not trigger stop":
    var stop = initStopM4()
    let vars = initStateVariables()
    let obs = initObservation(otPerceptual, "test", %*{})
    let action = initAction(ptThink, %*{})
    let (should_stop, _, _) = stop.checkStop(obs, vars, action)
    check not should_stop
```

### Test de résilience : Stress test

```nim
proc runStressTest*(cycles: int = 1000) =
  ## Simule N cycles et vérifie que le système ne crash pas
  var harness = initHarnessOrchestrator()
  var stopCount = 0

  for i in 0..<cycles:
    var obs = initObservation(
      if i mod 3 == 0: otPerceptual else: otEvent,
      "sensor", %*{"i": i}
    )
    obs.salience = rand(1.0)

    # Simuler un stress progressif
    if i > cycles div 2:
      harness.current_vars.v4_stress_level = float(i) / float(cycles)

    let policies = @[
      initPolicy(ptObserve, "look"),
      initPolicy(ptAct, "do"),
      initPolicy(ptThink, "analyze")
    ]

    let (action, should_continue) = harness.executeCycle(obs, policies)
    if not should_continue:
      stopCount += 1
      # Redémarrer le cycle
      harness = initHarnessOrchestrator()

  echo "Stress test: ", cycles, " cycles, ", stopCount, " arrêts"

runStressTest(1000)
```

### Test de variable V1-V5 : Régimes cognitifs

```nim
proc testCognitiveRegimes() =
  var harness = initHarnessOrchestrator()

  # Régime exploratoire (incertain, détendu)
  harness.current_vars.v1_precision = 0.2
  harness.current_vars.v4_stress_level = 0.1
  harness.current_vars.v5_urgency = 0.1
  echo "Mode: ", harness.m7_meta.current_mode  # "explore"

  # Régime exploitatoire (certain, urgent)
  harness.current_vars.v1_precision = 0.9
  harness.current_vars.v4_stress_level = 0.3
  harness.current_vars.v5_urgency = 0.8
  # Après quelques cycles: mode → "exploit"

  # Régime repos (fatigué)
  harness.current_vars.v3_fatigue_level = 0.9
  harness.m7_meta.effort_spent = harness.m7_meta.effort_budget * 0.9
  # Après quelques cycles: mode → "rest"
```

## 31.8 — Améliorations proposées

1. **Couplage réel avec l'Agent SDK** : Actuellement, le Harness fonctionne en standalone. L'intégration la plus puissante serait de faire du Harness le "cerveau" et de l'Agent SDK le "corps" :

```nim
proc cognitiveAgentLoop*(harness: var HarnessOrchestrator, agent: Agent,
                         userInput: string): Future[string] {.async.} =
  ## 1. Convertir l'input en Observation
  let obs = initObservation(otEvent, "user", %*{"text": userInput})

  ## 2. Cycle Harness → décide quoi faire
  let policies = @[
    initPolicy(ptThink, "analyze"),
    initPolicy(ptAct, "respond"),
    initPolicy(ptInquire, "ask_user")
  ]
  let (action, _) = harness.executeCycle(obs, policies)

  ## 3. Exécuter via Agent SDK si policy=Act
  if action.policy_type == ptAct:
    return await agent.run(userInput)
  elif action.policy_type == ptInquire:
    return "Quelles informations supplémentaires pouvez-vous me donner ?"
  elif action.policy_type == ptThink:
    return "Je réfléchis..."  # Cycle interne sans réponse
```

2. **Variables V1-V5 dynamiques** : Actuellement les variables sont mises à jour manuellement. Ajouter des règles automatiques : V2_arousal décroît exponentiellement avec le temps, V3_fatigue augmente linéairement, V4_stress réagit aux surprises, etc.

3. **M2 avec réseaux récurrents réels** : Le M2 actuel est un reservoir computing basique. Implémenter un vrai réseau récurrent (LSTM ou GRU) pour que l'état latent capture les dépendances temporelles longues.

4. **M3 avec Thompson Sampling** : La sélection de politique actuelle est statique. Thompson Sampling (échantillonnage bayésien) produirait une exploration plus intelligente : les politiques incertaines sont explorées ; les politiques bien connues sont exploitées.

5. **M4 avec hiérarchie de freins** : Ajouter un niveau supplémentaire — `slMeditate` — entre soft et critical. Un état de "suspension délibérative" où l'agent prend du recul avant d'agir, sans pour autant s'arrêter complètement.

6. **M6 avec replay nocturne** : Implémenter un mode "sommeil" où le Harness rejoue les épisodes de la journée (M6 replay) pour consolider les apprentissages (M5 update renforcé), analogue au sommeil paradoxal.

7. **Visualisation en temps réel** : Construire un dashboard qui affiche V1-V5 comme des jauges, les épisodes comme une timeline, et la compétition M3 comme un graphique en barres.

8. **Sérialisation complète** : Le Harness ne persiste pas son état. Ajouter `saveState()`/`loadState()` pour reprendre un cycle cognitif après un redémarrage.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Le Harness (`src/harness/harness_types.nim` et `src/harness/orchestrator.nim`)

#### Types d'état V1–V5 (`src/harness/harness_types.nim`, lignes 12–55)

```nim
type
  StateVariables* = object
    # V1: Precision / Confidence / Uncertainty
    v1_precision*: float     ## 0.0 = incertain, 1.0 = certain
    v1_confidence*: float    ## Calibration métacognitive
    v1_uncertainty*: float    ## Entropie ou variance estimée

    # V2: Arousal / Vigilance
    v2_arousal*: float       ## 0.0 = somnolent, 1.0 = hypervigilant
    v2_vigilance*: float      ## Sensibilité aux signaux

    # V3: Cost / Effort / Fatigue
    v3_effort_accumulated*: float    ## Coût cumulé
    v3_fatigue_level*: float          ## 0.0 = frais, 1.0 = épuisé
    v3_cost_perceived*: float         ## Coût subjectif actuel

    # V4: Stress / Threat Regime
    v4_stress_level*: float           ## 0.0 = détendu, 1.0 = stressé
    v4_threat_imminent*: bool         ## Mode menace activé
    v4_allostatic_load*: float        ## Charge allostatique cumulée

    # V5: Urgency / Time Pressure
    v5_urgency*: float                ## 0.0 = relax, 1.0 = urgent
    v5_time_pressure*: float          ## Contrainte temporelle objective
    v5_deadline_proximity*: float     ## 0.0 = loin, 1.0 = imminent
```

**Pourquoi ces 5 variables ?**  
Elles correspondent à la littérature neuroscientifique sur les systèmes régulateurs :
| Variable | Analogie biologique | Fonction dans l'agent |
|---|---|---|
| V1 | Cortex préfrontal | Estimation de la qualité de la prédiction |
| V2 | Système activateur réticulé | Niveau d'alerte |
| V3 | Anaérobie musculaire | Ressources cognitives consommées |
| V4 | Axe HPA (cortisol) | Réaction au stress et aux menaces |
| V5 | Horloge circadienne | Pression temporelle |

#### Le cycle cognitif (`src/harness/orchestrator.nim`, lignes 7–12)

```
o_t → [M1:Router] → x_t → [V*] → [M3:Gate] → a_t → [M4:Stop] → [M6:Memory]
                                       ↓
                                  [M5:Learning]
                                       ↓
                                  [M7:Meta]
```

**Description de chaque étape :**

1. **o_t (Observation)** : Signal sensoriel brut (`ObservationType` : perceptual, event, surprise, stop, social, interoceptive)
2. **M1 (Router)** : Choisit quel sous-modèle activer selon le type d'observation
3. **x_t (Latent State)** : Représentation interne de l'état courant
4. **V*** : Les variables d'état modulent l'activation des modules
5. **M3 (Gate)** : Sélectionne l'action parmi les politiques candidates
6. **a_t (Action)** : Action exécutée (ToolCall, message, etc.)
7. **M4 (Stop)** : Vérifie si l'action respecte les invariants de sécurité
8. **M5 (Learning)** : Met à jour les poids selon l'erreur de prédiction
9. **M6 (Memory)** : Stocke l'épisode dans la mémoire épisodique
10. **M7 (Meta)** : Ajuste le ratio exploration/exploitation et le budget d'effort

#### L'orchestrateur (`src/harness/orchestrator.nim`, lignes 49–82)

```nim
type
  HarnessOrchestrator* = object
    # Modules M1–M7
    m1_router*: RouterM1
    m2_state*: StateM2
    m3_gate*: PolicyGateM3
    m4_stop*: StopM4
    m5_learning*: LearningM5
    m7_meta*: MetaM7

    # État global
    current_vars*: StateVariables
    cycle_count*: int

    # Historique
    cycle_history*: seq[CognitiveCycle]

    # Configuration
    cycle_timeout*: float
    max_cycles*: int

    # Pré-allocation pour éviter les malloc par cycle
    m2_input_buffer*: seq[float]
    id_buffer*: array[64, char]    ## Buffer réutilisable pour formatter les IDs
```

**Optimisation clé : `id_buffer`**  
Au lieu d'allouer une nouvelle chaîne de caractères à chaque cycle pour les identifiants d'épisodes, l'orchestrateur réutilise un buffer pré-alloué de 64 caractères. Sur des centaines de milliers de cycles, cela évite des millions d'allocations mémoire.

### Idées d'amélioration (non implémentées)

- **M17 (World Model)** : Prédire l'état futur de l'environnement pour anticiper les conséquences des actions avant de les exécuter.
- **Parallel M1–M3** : Exécuter le routage, la représentation d'état et la sélection de porte en parallèle si les modules sont indépendants.
- **Neuromorphic simulation** : Exécuter le cycle cognitif sur un simulateur de spiking neural network (ex: NEST) au lieu d'un calcul numérique.
- **Curiosity module** : Ajouter une variable V6 (curiosity) qui modifie le ratio exploration/exploitation selon la surprise des observations.



---

*Voir aussi : Chapitre 34 (Tracing), Chapitre 38 (Dashboard), Chapitre 39 (Active Inference).*
