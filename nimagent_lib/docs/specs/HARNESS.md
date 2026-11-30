# DeepAgentNim Harness — Documentation Exhaus

## Table des matières

1. [Philosophie et architecture](#1-philosophie-et-architecture)
2. [Le cycle cognitif M1–M7](#2-le-cycle-cognitif-m1m7)
   - 2.1 M1 — Routeur de précision
   - 2.2 M2 — Réservoir d'état latent
   - 2.3 M3 — Porte de compétition politique
   - 2.4 M4 — Système d'arrêt d'urgence
   - 2.5 M5 — Apprentissage continu (TD)
   - 2.6 M6 — Mémoire épisodique prospective
   - 2.7 M7 — Méta-contrôle
3. [Variables d'état V1–V5](#3-variables-détat-v1v5)
4. [Mémoire et représentation](#4-mémoire-et-représentation)
   - 4.1 M6 épisodique
   - 4.2 M16 — Semantic Pointer Architecture
   - 4.3 Graphe sémantique
   - 4.4 M17 — Modèle du monde prospectif
5. [Modes de fonctionnement autonome](#5-modes-de-fonctionnement-autonome)
6. [Sécurité en couches](#6-sécurité-en-couches)
7. [Hooks du SDK et chaînage](#7-hooks-du-sdk-et-chaînage)
8. [Compilation et activation](#8-compilation-et-activation)
9. [Scénarios de situation](#9-scénarios-de-situation)
10. [Apprentissage et progressivité](#10-apprentissage-et-progressivité)

---

## 1. Philosophie et architecture

Le harnais DeepAgentNim est une couche cognitive optionnelle qui s'empile **au-dessus** du SDK de l'agent (`agent.nim`), jamais à l'intérieur. Il respecte deux règles absolues :

- **La sécurité du SDK n'est jamais désactivée** — le harnais ajoute des couches, il n'en supprime aucune.
- **Le harnais est optionnel** — il compile conditionnellement avec `-d:withHarness`. Sans ce flag, l'agent fonctionne en mode *light* avec un harnais minimal (M1–M7 simplifiés).

### Architecture en sandwich

```
┌─────────────────────────────────────────┐
│  HITL (Humain dans la boucle)           │  ← Couche 4 : confirmation explicite
├─────────────────────────────────────────┤
│  Superviseur cognitif (secCognitif)     │  ← Couche 3 : raisonnement sur les règles
├─────────────────────────────────────────┤
│  Hard Stop + Invariants de sécurité     │  ← Couche 2c/2b : chemins système, fatigue
├─────────────────────────────────────────┤
│  Harnais M1–M7 + V1–V5                  │  ← Couche 2 : cycle cognitif complet
├─────────────────────────────────────────┤
│  SDK Security (validateur générique)    │  ← Couche 1 : injection, paramètres
├─────────────────────────────────────────┤
│  LLM Provider (OpenAI, Ollama, etc.)    │  ← Moteur de langage
└─────────────────────────────────────────┘
```

Le harnais intercepte les messages et les appels d'outils via des **hooks enrichis** (`beforeInferenceEnriched`, `beforeToolCall`, `afterToolCallEnriched`, `onCycleEnd`, `onInferenceBypass`). Ces hooks sont **chaînés** : si un hook existait avant l'installation du harnais, il est conservé et appelé après le harnais.

---

## 2. Le cycle cognitif M1–M7

À chaque tour de boucle ReAct de l'agent, le harnais exécute un cycle cognitif complet :

```
o_t (Observation) → M1(Routing) → x_t(M2) → v_t(V*) → M3(Sélection) → a_t → M4(Stop) → M6(Mémoire)
                                                        ↓
                                                  M5(Apprentissage)
                                                        ↓
                                                  M7(Méta-contrôle)
```

### 2.1 M1 — Routeur de précision

**Fichier** : `src/cognitive_harness/m1_precision_router.nim`

M1 décide si une observation mérite d'être admise dans le cycle cognitif.

- `computeRouting(obs, vars)` : calcule des poids de routage en fonction de la salience de l'observation et des variables V1–V5.
- `shouldAdmit(weights, obs, vars)` : applique trois mécanismes :
  - **T1** — Seuil allostatique adaptatif : le seuil d'admission monte si l'agent est fatigué (V3 élevé) ou stressé (V4 élevé).
  - **T2** — Surprise gating : une observation surprenante (erreur de prédiction forte) passe toujours, quelle que soit la fatigue.
  - **T3** — Habituation : si une source envoie trop de signaux répétitifs, le seuil monte pour cette source spécifique.

**Exemple** : un capteur de température envoie une valeur toutes les 100 ms. M1 réduit progressivement la salience de cette source (habituation T3), sauf si la température dépasse soudainement un seuil (surprise T2).

### 2.2 M2 — Réservoir d'état latent

**Fichier** : `src/cognitive_harness/m2_reservoir.nim`

M2 maintient un état latent `x_t` (vecteur de dimension réduite, typiquement 64) qui encode le contexte récent.

- `activate(inputVec, salience, precision)` : met à jour le réservoir (Echo State Network).
- L'état latent contient un historique circulaire fixe de 20 pas de temps (`CircularBuffer`), évitant toute allocation dynamique dans la boucle chaude.
- La **stabilité** de l'état (`latent.stability`) indique si l'agent est sur un attracteur (compréhension stable) ou en transition.

**Exemple** : après 5 cycles identiques, `stability` approche 1.0. Si un événement inattendu arrive, `stability` chute à 0.2 et l'agent passe en mode vigilant.

### 2.3 M3 — Porte de compétition politique

**Fichier** : `src/cognitive_harness/m3_policy_competition.nim`

M3 sélectionne une politique `π` parmi des candidates par compétition explicite. Ce n'est **pas** le LLM qui choisit.

Types de politiques (`PolicyType`) :
- `ptObserve` — Perception active
- `ptThink` — Raisonnement interne
- `ptAct` — Action externe (outil)
- `ptRetrieve` — Récupération mémoire
- `ptReplay` — Simulation interne
- `ptInquire` — Demande d'information
- `ptPlan` — Planification long-horizon
- `ptRest` — Récupération
- `ptStop` — Arrêt d'urgence

Méthodes de compétition (`CompetitionMethod`) :
- `cmWinnerTakeAll` — Argmax (sélection déterministe)
- `cmSoftmax` — Sélection probabiliste par distribution softmax
- `cmEpsilonGreedy` — Exploration aléatoire avec probabilité ε

**Modulation V1–V5 + sécurité (EXP-006)** :
- V1 faible (incertain) → bonus pour `ptObserve` et `ptInquire`
- V3 élevé (fatigué) → pénalité sur les actions coûteuses
- V5 élevé (urgent) → bonus pour `ptAct`, pénalité pour `ptPlan`
- Couche `slHARD_STOP` active → pénalité sur les actions dangereuses
- `secCognitif` → bonus pour `ptThink`, pénalité forte sur actions dangereuses
- `secAlways` → valeur attendue = -∞ pour les actions dangereuses

**Exemple** : l'agent détecte une menace (V4=true, slHARD_STOP actif). M3 pénalise les actions `ptAct` et favorise `ptObserve` ou `ptThink`.

### 2.4 M4 — Système d'arrêt d'urgence

**Fichier** : `src/cognitive_harness/m4_interrupt_system.nim`

M4 est un frein de sécurité qui peut interrompre une action avant exécution.

- `checkStop(obs, vars, action)` : évalue si l'action doit être arrêtée
- `triggerStop(reason, level)` : génère un `StopEvent`
- Niveaux d'arrêt : `slWarning`, `slCritical`
- Si `slCritical` → arrêt global du cycle, l'action est marquée `stopped = true`

### 2.5 M5 — Apprentissage continu (TD)

**Fichier** : `src/cognitive_harness/m5_continuous.nim`

M5 apprend la valeur des états latents par **apprentissage par différence temporelle** (TD) sur le réservoir M2.

- `updateEventDriven(x_t, reward, x_tp1, surprise)` : met à jour les poids avec un taux d'apprentissage α adaptatif
- Plus la surprise est grande, plus α est élevé (apprentissage rapide en cas d'événement inattendu)
- Les pseudo-récompenses prospectives de M6 (pression de deadline) sont injectées dans `totalReward`

**Exemple** : l'agent réussit une action autonome → récompense +0.1. Il échoue → récompense -0.5. M5 ajuste la valeur prédite de l'état latent correspondant.

### 2.6 M6 — Mémoire épisodique prospective

**Fichier** : `src/cognitive_harness/m6_memory.nim`

M6 stocke des épisodes sous forme de binding **qui-quoi-où-quand-valence**.

Niveaux de mémoire :
- `mlWorking` — Court terme (quelques cycles)
- `mlEpisodic` — Long terme épisodique
- `mlProspective` — Buts futurs avec gradients temporels

Fonctions clés :
- `computeTemporalGradient(goal, now)` : pression de deadline
- `backwardChain(goal)` : chaînage arrière pour planifier
- `allocateBudget(budget, goals)` : allocation du budget d'effort M7→M6

**Exemple** : un but prospectif "déployer à 18h" génère un gradient croissant à mesure que l'heure approche. Ce gradient est injecté comme pseudo-récompense dans M5.

### 2.7 M7 — Méta-contrôle

**Fichier** : `src/cognitive_harness/m7_meta.nim`

M7 alloue le contrôle cognitif et bascule entre modes.

- `explore_exploit_ratio` : balance entre exploration et exploitation
- `effort_budget` : budget d'effort total (décroît avec la fatigue)
- `effort_spent` : effort déjà dépensé
- `current_mode` : `"explore"`, `"exploit"`, `"rest"`

**Transitions** :
- Si M5 prédit une valeur > 0.5 → mode `"exploit"`
- Si M5 prédit une valeur ≤ 0.5 → mode `"explore"`
- Si effort dépensé > 80 % du budget → mode `"rest"`

---

## 3. Variables d'état V1–V5

Ces variables modulent explicitement tout le système. Elles sont **calibrables** et **inspectables** (pas cachées dans du texte).

| Variable | Signification | Plage | Impact |
|----------|---------------|-------|--------|
| **V1** | Précision / Confiance / Incertitude | 0.0–1.0 | Faible V1 → bonus exploration (M3) |
| **V2** | Arousal / Vigilance | 0.0–1.0 | Faible V2 → écriture WM facilitée (M3) |
| **V3** | Effort accumulé / Fatigue / Coût perçu | 0.0–1.0 | Haut V3 → actions coûteuses pénalisées |
| **V4** | Stress / Menace imminente | 0.0–1.0 + bool | Menace → observe plutôt qu'agir |
| **V5** | Urgence / Pression temporelle | 0.0–1.0 | Haut V5 → action rapide bonus, plan pénalisé |

**Mise à jour** : `updateVariablesFromContext` dans `cognitive_cycle.nim` ajuste V1–V5 à chaque cycle selon le type d'observation et son salience.

---

## 4. Mémoire et représentation

### 4.1 M6 épisodique

Chaque cycle produit un `EpisodicEntry` avec :
- `o_t` : l'observation initiale
- `x_t` : l'état latent M2
- `v_t` : les variables V1–V5
- `pi_t` : la politique choisie
- `a_t` : l'action exécutée
- Binding relationnel : `who`, `what`, `where`, `when_field`, `valence`

### 4.2 M16 — Semantic Pointer Architecture

**Fichier** : `src/cognitive_harness/m16_semantic_pointers.nim`

M16 encode les épisodes dans un espace vectoriel à haute dimension (4096-dim). Chaque épisode est un pointeur sémantique compressé.

- `encodeEpisode(who, what, where, valence)` : crée un vecteur sémantique
- `encodeStateVariables(vars)` : encode l'état émotionnel/cognitif
- Les pointeurs supportent des opérations de décodage approximatif

### 4.3 Graphe sémantique

**Fichier** : `src/memory/semantic.nim`

Un graphe de concepts avec activation spreading. Quand le harnais détecte un concept dans le message utilisateur, il active le graphe (`spreadActivation`) et injecte le contexte sémantique dans le prompt LLM sous forme de message système temporaire.

### 4.4 M17 — Modèle du monde prospectif

**Fichier** : `src/cognitive_harness/m17_world_state.nim`

M17 maintient un graphe du monde pour la simulation de trajectoires.

- `ProspectiveGraph` : nœuds (états) + arêtes (transitions probabilistes)
- `simulateTrajectory(startId, steps)` : génère une trajectoire simulée
- `evaluateTrajectory(traj)` : évalue la trajectoire avec M5

Utilisé en mode `ptPlan` pour la planification long-horizon.

---

## 5. Modes de fonctionnement autonome

Le harnais peut fonctionner selon quatre modes, décidés dynamiquement à chaque cycle selon V1–V5 :

| Mode | Condition d'activation | Comportement |
|------|------------------------|--------------|
| **hmObserveOnly** | V2 < 0.3 et V5 < 0.2 | Pas d'action. M2 encode l'état, M6 stocke des épisodes passifs. Le LLM reçoit un résumé d'observation. |
| **hmMixed** | Par défaut | Le harnais enrichit le contexte (injection sémantique + cycle M1–M7), puis laisse le LLM décider. |
| **hmAutonomous** | V4 menace + layers actifs, OU V3 fatigue > 0.8 | Le harnais contourne le LLM. Il génère directement un `Message(Assistant)` avec des `toolCalls` basés sur l'action M3. |
| **hmLLMOnly** | V1 < 0.3 et peu d'expérience autonome | Le harnais se désactive et laisse le LLM reprendre le contrôle (l'agent est "perdu"). |

### Logique de transition

```
Si menace (V4=true) + sécurité active :
    → hmAutonomous  (l'agent réagit seul, pas le temps d'attendre le LLM)

Sinon si fatigue extrême (V3 > 0.8) :
    → hmAutonomous  (économie d'énergie, éviter le coût du LLM)

Sinon si calme (V2 < 0.3 et V5 < 0.2) :
    → hmObserveOnly  (pas d'urgence, observation passive)

Sinon si perdu (V1 < 0.3 et < 3 succès autonomes) :
    → hmLLMOnly  (besoin d'aide du LLM)

Sinon :
    → hmMixed  (comportement normal enrichi)
```

### Progressivité de l'autonomie

Le mode `hmAutonomous` est **progressif** :
- Les 10 premiers succès autonomes : les outils dangereux (`isDangerousAction`) sont bloqués même en mode autonome
- Au-delà de 10 succès : l'agent peut agir seul sur tous les outils (sauf HITL si `secAlways`)

---

## 6. Sécurité en couches

Le harnais ajoute 4 couches de sécurité au-dessus du SDK :

### Couche 1 — SDK Security
**Fichier** : `src/core/security.nim`

`initGenericValidator().validateParameters(args)` vérifie que les arguments respectent le schéma JSON de l'outil. C'est la dernière ligne de défense du SDK et elle est **toujours active**.

### Couche 2b — Invariants de sécurité
**Fichier** : `src/cognitive_harness/safety_invariants.nim`

`validateAction(action, vars)` vérifie des invariants comme :
- Pas d'action si fatigue > 0.9
- Pas d'action si stress > 0.95
- Pas d'action si arousal < 0.1 (agent "endormi")

### Couche 2c — Hard Stop
**Fichier** : `src/cognitive_harness/hard_stop.nim`

`checkAction(toolName, target)` bloque les chemins système critiques (`/etc`, `/root`, `/boot`) et les patterns d'injection (`;`, `&&`, `||`, `` ` ``, `$( )`).

### Couche 3 — Superviseur cognitif
**Fichier** : `src/reflexive/security_check.nim`

Activé uniquement si `securityLevel == secCognitif`. Utilise un contexte de règles explicites et `runCognitifCheck` pour valider les actions à risque (`click`, `write`, `exec`, `bash`).

### Couche 4 — HITL
Si `securityLevel == secAlways`, ou si l'action est dangereuse en `secStandard`/`secCognitif`, l'agent demande une confirmation utilisateur (`Confirmer ? y/N`).

**Traçabilité** : chaque blocage est journalisé dans M6 avec le nom de la couche responsable (`SecurityViolation` + raison).

---

## 7. Hooks du SDK et chaînage

Le harnais utilise 6 hooks (dont 1 nouveau) :

| Hook | Type | Rôle du harnais |
|------|------|-----------------|
| `beforeInferenceEnriched` | `seq[Message] → seq[Message]` | Injection sémantique + cycle M1–M7 + décision de mode |
| `afterInferenceEnriched` | `Message → void` | Annotation cognitive possible (réécriture selon V1) |
| `beforeToolCall` | `(toolName, args) → bool` | Sécurité en couches (Layer 1→4) |
| `afterToolCallEnriched` | `(toolName, result) → void` | Résutation/annotation du résultat |
| `onCycleEnd` | `(step, response) → void` | Apprentissage M5, mémoire M6, pointeurs M16, sauvegardes disque |
| `onInferenceBypass` | `seq[Message] → Option[Message]` | **NOUVEAU** — Bypass du LLM en mode autonome |

**Chaînage** : si un hook existait avant l'installation du harnais (ex. défini par l'utilisateur), il est sauvegardé dans `oldXxx` et appelé **après** le harnais. Ainsi, le harnais ne supprime jamais la logique utilisateur.

---

## 8. Compilation et activation

### Mode light (par défaut)

```bash
nim check src/nimagent.nim
```

En mode light, le harnais est un orchestrateur simplifié (`src/cognitive_harness/orchestrator.nim`) qui :
- Exécute M1–M7 avec des implémentations légères
- Ne contient pas le réservoir M2 complet, ni M5 TD learning, ni M16
- Supporte `hmMixed` et `hmObserveOnly` uniquement
- Reste fonctionnel pour la sécurité en couches et l'injection sémantique

### Mode deep (`-d:withHarness`)

```bash
nim check -d:withHarness src/nimagent.nim
```

En mode deep, le harnais utilise `src/cognitive_harness/cognitive_cycle.nim` avec :
- Réservoir M2 complet (Echo State Network, 64-dim)
- M5 TD learning continu sur réservoir
- M16 Semantic Pointer Architecture
- M17 modèle du monde prospectif
- Appliance (crédit assignment) avec `CreditTracker`
- Compétition M3 contextualisée (EXP-006)
- Support complet des 4 modes autonomes

### Différence de taille binaire

Le mode deep ajoute environ 30–40 % de code au binaire final. Le réservoir M2 et l'espace vectoriel M16 sont les plus coûteux en mémoire (quelques Mo). En mode light, l'empreinte mémoire du harnais est négligeable (< 100 Ko).

---

## 9. Scénarios de situation

### Scénario A — Agent calme, tâche routinière

**Conditions** : V2 = 0.2, V5 = 0.1, pas de menace, message utilisateur banal.

**Déroulement** :
1. `beforeInferenceEnriched` : injection sémantique (aucun concept activé).
2. Cycle M1–M7 : M1 admet l'observation, M2 reste stable, M3 sélectionne `ptThink`.
3. Décision de mode : V2 < 0.3 et V5 < 0.2 → **`hmObserveOnly`**.
4. `onInferenceBypass` : retourne un message assistant "Observation passive en cours. V1 précision: 0.5..."
5. Le LLM est court-circuité. Aucun outil n'est appelé.
6. `onCycleEnd` : M6 stocke un épisode passif, M5 apprend récompense 0.0.

### Scénario B — Menace détectée

**Conditions** : L'agent détecte une tentative d'accès à `/etc/passwd`. V4 = true, slHARD_STOP activé.

**Déroulement** :
1. `beforeToolCall` : Hard Stop (Layer 2c) bloque l'action. M3 voit `slHARD_STOP` dans `activeLayers`.
2. `beforeInferenceEnriched` : V4 menace + layers actifs → **`hmAutonomous`**.
3. `onInferenceBypass` : le harnais génère un message avec un appel à un outil de défense (ex. `log_security_event`).
4. Le LLM n'est pas appelé. L'outil s'exécute immédiatement.
5. `onCycleEnd` : si succès, `autonomous_success_count += 1`.

### Scénario C — Fatigue extrême

**Conditions** : L'agent a exécuté 500 cycles sans pause. V3 fatigue = 0.85.

**Déroulement** :
1. `beforeInferenceEnriched` : V3 > 0.8 → **`hmAutonomous`**.
2. M3 pénalise fortement les actions `ptAct` (coût élevé).
3. `onInferenceBypass` : M3 a sélectionné `ptRest` ou `ptObserve`. Le harnais génère un message sans toolCalls ou avec un outil léger.
4. Le LLM est épargné (économie de tokens et de latence).

### Scénario D — Agent perdu

**Conditions** : Nouvelle tâche complexe jamais vue. V1 = 0.15, aucune stratégie autonome viable.

**Déroulement** :
1. `beforeInferenceEnriched` : V1 < 0.3 et `autonomous_success_count < 3` → **`hmLLMOnly`**.
2. `onInferenceBypass` : retourne `none(Message)`.
3. Le LLM est appelé normalement avec le contexte enrichi.
4. Le harnais reste en surveillance (Layer 1–2 actifs dans `beforeToolCall`).

### Scénario E — Action dangereuse avec HITL

**Conditions** : L'agent veut exécuter `exec` avec `rm -rf`. `securityLevel = secStandard`.

**Déroulement** :
1. LLM génère un appel à `exec`.
2. `beforeToolCall` :
   - Layer 1 (SDK) : arguments valides → passe.
   - Layer 2b (Invariants) : passe.
   - Layer 2c (Hard Stop) : détecte `exec` → bloque OU passe selon la cible.
   - Layer 4 (HITL) : `isDangerousAction("exec")` = true → demande confirmation.
3. Si l'utilisateur tape `N` → action annulée, blocage loggé dans M6.
4. Si l'utilisateur tape `y` → action exécutée, `afterToolCallEnriched` résultat loggé.

---

## 10. Apprentissage et progressivité

### Cycle d'apprentissage autonome

1. **Phase initiale** (`hmMixed`) : le harnais enrichit le contexte mais laisse le LLM décider. M5 observe les résultats.
2. **Phase de transition** : après 3–5 succès autonomes sur des tâches simples, le harnais commence à suggérer `hmAutonomous` pour les tâches familières.
3. **Phase autonome** (`hmAutonomous`) : le harnais contrôle entièrement. Les outils dangereux restent bloqués jusqu'à 10 succès.
4. **Phase mature** : l'agent peut fonctionner sans LLM pendant des séquences entières, ne réactivant le LLM que pour les tâches inconnues (`hmLLMOnly`).

### Rétroaction

- **Succès autonome** (`not pending_action.stopped`) : `autonomous_success_count += 1`, M5 reçoit récompense +0.1.
- **Échec autonome** (`pending_action.stopped`) : M5 reçoit récompense -0.5, M6 loggue `SecurityViolation`.
- **Observation passive** (`hmObserveOnly`) : M5 reçoit récompense 0.0. Si un événement urgent survient ensuite, l'erreur de prédiction est forte → α élevé → apprentissage rapide.

### Persistance

À chaque `onCycleEnd` :
- M5 : `agent_name_harness_weights.json`
- M6 : `agent_name_m6_episodic.json`
- M16 : `agent_name_m16_symbols.json`
- Graphe sémantique : `agent_name_semantic_graph.json`

Au redémarrage de l'agent, `initAgentHarness` recharge automatiquement ces fichiers si ils existent.

---

*Documentation générée le 2026-05-17 pour la Phase 4 (Mode Autonome) du harnais DeepAgentNim.*
