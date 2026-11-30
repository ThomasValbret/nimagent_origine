# nimagent — Autonomie, Missions et Contexte Long Terme
## ======================================================

Documentation du système d'autonomie de nimagent : missions long terme, composition de contexte, skills, et cycle autonome.

---

## Table des matières

1. [Philosophie](#1-philosophie)
2. [Architecture](#2-architecture)
   - 2.1 Mission Manager
   - 2.2 Context Composer
   - 2.3 Autonomy Engine
   - 2.4 Skill Manager
3. [Configuration](#3-configuration)
4. [Missions](#4-missions)
   - 4.1 Création et priorité
   - 4.2 Récurrence et persistance
   - 4.3 Décomposition automatique
5. [Composition de contexte](#5-composition-de-contexte)
   - 5.1 Budget tokens
   - 5.2 Sélection de skills
   - 5.3 Injection mémoire
6. [Cycle autonome](#6-cycle-autonome)
   - 6.1 Autonomy Engine
   - 6.2 Hooks du SDK
   - 6.3 Bypass LLM (mode autonome)
7. [Skills](#7-skills)
8. [Outils intégrés](#8-outils-intégrés)
   - 8.1 Mission tools
   - 8.2 Daemonization
9. [Exemples d'usage](#9-exemples-dusage)
10. [API Programmatique](#10-api-programmatique)

---

## 1. Philosophie

Le SDK nimagent fournit deux modes de fonctionnement :

- **Mode interactif** (défaut) : l'agent répond à des prompts un par un via `agent.run()` ou `agent.chatLoop()`.
- **Mode autonome** (optionnel) : l'agent se gère ses propres missions long terme, compose son contexte, et peut même court-circuiter le LLM quand le harnais le décide.

**Règles absolues** :
- L'autonomie est **désactivée par défaut** (`autonomyEnabled: false`).
- Les missions ne sont disponibles que si `autonomyEnabled = true`.
- Le swarm de subagents est **désactivé par défaut** (`swarmEnabled: false`).
- Le daemonization est **désactivé par défaut** (compile avec `-d:withDaemon`).
- Toutes les valeurs par défaut sont présentes ; aucune configuration manuelle n'est requise pour un agent basique.

---

## 2. Architecture

```
┌─────────────────────────────────────────┐
│  Utilisateur / Appelant                 │
├─────────────────────────────────────────┤
│  AutonomyEngine                         │
│  ├─ MissionControl (file/priorities)   │
│  ├─ ContextComposer (token budget)     │
│  ├─ CognitiveAppliance (décomposition) │
│  └─ IntrospectionEngine (M7)           │
├─────────────────────────────────────────┤
│  Agent (SDK)                            │
│  ├─ AgentConfig (autonomyEnabled, ...) │
│  ├─ RuntimeHooks (bypass, enriched)    │
│  ├─ SkillManager (skills/*.json)       │
│  └─ ToolRegistry (builtin + custom)    │
├─────────────────────────────────────────┤
│  LLM Provider (OpenAI, Ollama, etc.)  │
└─────────────────────────────────────────┘
```

### 2.1 Mission Manager

`MissionControl` (src/autonomous_harness/mission_manager.nim) gère une file de missions priorisées avec persistance JSON optionnelle.

- `addMission()` — ajoute une mission avec priorité et récurrence
- `pickNextMission()` — sélectionne la mission la plus urgente
- `setActiveMission()` / `getActiveMission()` — mission courante
- `save()` / `load()` — persistance JSON (`missions.json` par défaut)

### 2.2 Context Composer

`ContextComposer` (src/memory/context_composer.nim) construit le contexte LLM avec un budget tokens alloué dynamiquement.

- Réserve système + conversation + skills + épisodes + mission
- Sélection lexicale des skills pertinents
- Injection de la mémoire de travail (working memory)
- Injection de l'état mission actif

### 2.3 Autonomy Engine

`AutonomyEngine` (src/autonomous_harness/autonomy_engine.nim) orchestre le cycle autonome.

- `runAutonomousLoop()` — boucle async continue
- `processOneCycle()` — exécute une étape de mission
- `ensureDecomposed()` — décompose automatiquement une mission sans étapes
- Installe des hooks `beforeInferenceEnriched` et `onCycleEnd`

### 2.4 Skill Manager

`SkillManager` (src/skills/skill_manager.nim) charge et injecte automatiquement des skills JSON dans le contexte système.

---

## 3. Configuration

### AgentConfig (champs liés à l'autonomie)

```nim
AgentConfig(
  autonomyEnabled: false,    # Active les missions et l'autonomie
  swarmEnabled: false,        # Active le swarm de subagents
  maxSubAgents: 5,            # Nombre max de sous-agents
  subAgentModel: "",          # Modèle spécifique pour les sous-agents
  control: defaultControlConfig()
)
```

**Modification runtime** (via CLI, socket, ou fichier) :
```json
{"command":"set","field":"config.autonomyenabled","value":"true"}
{"command":"set","field":"config.swarmenabled","value":"true"}
{"command":"set","field":"config.maxsubagents","value":"10"}
```

**Par défaut** : un agent créé avec `newAgent()` n'a ni autonomie ni swarm. Il suffit de passer un `AgentConfig` surchargé pour activer.

---

## 4. Missions

### 4.1 Création et priorité

Une mission a un objectif, un contexte, une priorité et une récurrence.

| Priorité | Description |
|----------|-------------|
| `mpLow` | Tâche de fond |
| `mpNormal` | Tâche standard (défaut) |
| `mpHigh` | Urgente |
| `mpCritical` | Bloque les autres missions |

**Via API** :
```nim
let engine = newAutonomyEngine(agent)
let id = engine.addMission(
  objective = "Classer les dossiers téléchargements",
  context = "Ne pas toucher aux fichiers .nim",
  priority = mpHigh,
  recurrence = mrDaily,
  intervalMinutes = 0
)
```

**Via outil** (si `autonomyEnabled = true`) :
```json
{
  "name": "add_mission",
  "arguments": "{\"objective\":\"Classer les dossiers\",\"priority\":\"high\",\"recurrence\":\"daily\"}"
}
```

### 4.2 Récurrence et persistance

| Récurrence | Description |
|------------|-------------|
| `mrOnce` | Une seule exécution |
| `mrIntervalMinutes` | Toutes les N minutes |
| `mrIntervalHours` | Toutes les N heures |
| `mrDaily` | Une fois par jour |
| `mrOnBoot` | Au démarrage de l'autonomie |

Les missions sont sauvegardées automatiquement dans `missions.json` (configurable via `AutonomyConfig.missionPersistPath`).

### 4.3 Décomposition automatique

Si une mission n'a pas d'étapes explicites et que `autoDecompose = true` (défaut), l'`AutonomyEngine` utilise le `CognitiveAppliance` pour la décomposer en sous-tâches exécutables.

---

## 5. Composition de contexte

### 5.1 Budget tokens

Le `ContextComposer` répartit un budget total (défaut 8192 tokens) :

| Budget | Part | Description |
|--------|------|-------------|
| `systemReserve` | 10% max 500 | Réservé au system prompt |
| `conversationReserve` | 50% max 4000 | Messages courants |
| `skillBudget` | 1/3 restant | Skills pertinents |
| `episodeBudget` | 1/3 restant | Épisodes de mémoire épisodique |
| `missionBudget` | 1/3 restant | État de la mission active |

### 5.2 Sélection de skills

Les skills sont scorés par chevauchement lexical avec l'objectif de la mission. Les meilleurs sont injectés jusqu'à épuisement du budget.

### 5.3 Injection mémoire

Le contexte enrichi contient, dans l'ordre :

1. **Mission active** (haute priorité)
2. **Working memory** (items activés > 0.1)
3. **Skills pertinents**
4. **Épisodes pertinents**
5. **Conversation courante**

---

## 6. Cycle autonome

### 6.1 Autonomy Engine

La boucle `runAutonomousLoop()` exécute en continu :

1. **Pick** — choisit la mission la plus prioritaire
2. **Decompose** — décompose si nécessaire
3. **Execute** — exécute `stepsPerCycle` étapes via `CognitiveAppliance`
4. **Reflect** — mise à jour M5/M6 (si harnais actif)
5. **Persist** — sauvegarde toutes les 10 cycles

Le cycle s'interrompt proprement sur `stop()`, `pause()`, ou après `maxConsecutiveFailures` échecs (défaut 5).

### 6.2 Hooks du SDK

L'`AutonomyEngine` s'enregistre sur deux hooks de `RuntimeHooks` :

- `beforeInferenceEnriched` — injecte le contexte enrichi avant l'appel LLM
- `onCycleEnd` — incrémente le compteur de cycles et met à jour l'introspection

Ces hooks sont **chaînés** : si l'agent avait déjà des hooks définis, ils sont préservés.

### 6.3 Bypass LLM (mode autonome)

Quand le harnais est compilé (`-d:withHarness`), le hook `onInferenceBypass` permet au harnais de générer une réponse sans appeler le LLM. C'est utilisé en mode `hmAutonomous` ou `hmObserveOnly`.

Dans le SDK pur (sans harnais), ce hook est disponible mais inactif par défaut.

---

## 7. Skills

Les skills sont des fichiers JSON placés dans `skills/` (par défaut) ou un répertoire configuré.

### Format d'un skill

```json
{
  "name": "code_review",
  "description": "Guide de revue de code Nim",
  "content": "Vérifie toujours : 1. Gestion d'erreurs, 2. Fuites mémoire, 3. ..."
}
```

### Chargement automatique

`newAgent()` crée un `SkillManager` et charge le cache au démarrage. Les skills sont injectés dans le contexte à chaque cycle si le `ContextComposer` les juge pertinents.

### API programmatique

```nim
let sk = newSkillManager()
sk.loadSkills("./custom_skills")
let eve = newAgent("eve", provider, skills = sk)
```

---

## 8. Outils intégrés

### 8.1 Mission tools

Si `autonomyEnabled = true`, les outils suivants sont automatiquement enregistrés dans le `ToolRegistry` :

| Outil | Description |
|-------|-------------|
| `add_mission` | Ajoute une mission avec objectif, priorité, récurrence |
| `list_missions` | Liste toutes les missions actives |
| `remove_mission` | Supprime une mission par ID |
| `pause_autonomy` | Met la boucle autonome en pause |
| `resume_autonomy` | Reprend la boucle autonome |
| `autonomy_status` | Retourne le statut complet (mode, missions, cycles) |

**Enregistrement** :
```nim
let engine = newAutonomyEngine(agent)
registerMissionTools(agent, engine)
```

> Si `autonomyEnabled = false`, `registerMissionTools` est silencieusement ignoré.

### 8.2 Daemonization

Compile avec `-d:withDaemon` et appelle `daemonize()` au début du `main` :

```nim
import nimagent

when defined(withDaemon):
  daemonize()  # Le parent quitte, l'agent tourne en arrière-plan

let eve = newAgent("eve", provider)
# ...
```

**POSIX uniquement**. Sur Windows, `daemonize()` est un no-op avec un warning de compilation.

---

## 9. Exemples d'usage

### Scénario A — Agent autonome classifieur

```nim
import nimagent

let provider = newOpenAIProvider(getApiKey())
let eve = newAgent("eve", provider, config = AgentConfig(
  autonomyEnabled: true,
  autoSaveMemory: true
))

let engine = newAutonomyEngine(eve)
registerMissionTools(eve, engine)

# L'agent peut recevoir une mission via chat ou outil
eve.chatLoop()  # L'utilisateur dit : "Classe mes téléchargements tous les jours"
```

### Scénario B — Agent démon surveillance

```nim
import nimagent

when defined(withDaemon):
  daemonize()

let eve = newAgent("watchdog", provider, config = AgentConfig(
  autonomyEnabled: true,
  heartbeatMs: 30000  # Vérifie toutes les 30s
))

let engine = newAutonomyEngine(eve, config = AutonomyConfig(
  cycleDelayMs: 30000,
  autoDecompose: true
))
registerMissionTools(eve, engine)

# Ajout d'une mission par code
engine.addMission(
  objective = "Surveiller les logs et alerter sur ERROR",
  recurrence = mrIntervalMinutes,
  intervalMinutes = 5
)

waitFor engine.runAutonomousLoop()
```

### Scénario C — Swarm de recherche

```nim
let eve = newAgent("eve", provider, config = AgentConfig(
  swarmEnabled: true,
  maxSubAgents: 3,
  subAgentModel: "gpt-4o-mini"
))
# Le swarm est activé ; les subagents peuvent être invoqués par outil
# (documentation swarm dans SWARM.md)
```

---

## 10. API Programmatique

### AutonomyEngine

```nim
proc newAutonomyEngine*(
  agent: Agent,
  config: AutonomyConfig = defaultAutonomyConfig(),
  appliance: CognitiveAppliance = nil
): AutonomyEngine

proc addMission*(engine: AutonomyEngine; objective, context: string;
                 priority: MissionPriority = mpNormal;
                 recurrence: MissionRecurrence = mrOnce;
                 intervalMinutes: int = 0): string

proc runAutonomousLoop*(engine: AutonomyEngine): Future[void] {.async.}
proc stop*(engine: AutonomyEngine)
proc pause*(engine: AutonomyEngine)
proc resume*(engine: AutonomyEngine)
proc getStatus*(engine: AutonomyEngine): JsonNode
```

### ContextComposer

```nim
proc newContextComposer*(
  skillManager: SkillManager = nil;
  episodicMem: EpisodicMemory = nil;
  semanticMem: SemanticMemory = nil;
  workingMem: WorkingMemory = nil;
  missionControl: MissionControl = nil;
  maxTokens: int = 8192
): ContextComposer

proc composeContext*(
  composer: ContextComposer;
  objective: string;
  currentMessages: seq[Message]
): seq[Message]
```

### MissionControl

```nim
proc initMissionControl*(persistPath: string = "missions.json"): MissionControl
proc addMission*(mc: MissionControl; objective, context, owner: string;
                 priority: MissionPriority;
                 recurrence: MissionRecurrence;
                 intervalMinutes: int): string
proc pickNextMission*(mc: MissionControl): MissionState
proc save*(mc: MissionControl)
proc load*(mc: MissionControl)
```

### Agent (nouveaux champs)

```nim
type AgentConfig = object
  # ... champs existants ...
  autonomyEnabled*: bool   # Active missions + outils mission
  swarmEnabled*: bool      # Active le swarm de subagents
  maxSubAgents*: int       # Nombre max de subagents
  subAgentModel*: string   # Modèle dédié aux subagents

type RuntimeHooks = ref object
  # ... hooks existants ...
  onInferenceBypass*: proc(agent: Agent, context: seq[Message]): Future[Option[Message]] {.async.}
```

### Injection automatique du nom

À chaque appel d'outil, le champ `agent_name` est automatiquement ajouté aux arguments JSON s'il n'est pas déjà présent. Cela permet aux outils de connaître leur appelant sans configuration manuelle.

---

## Résumé des modifications récentes

| Fichier | Changement |
|---------|------------|
| `src/agent.nim` | Ajout `autonomyEnabled`, `swarmEnabled`, `maxSubAgents`, `subAgentModel` dans `AgentConfig` et `defaultConfig()` ; injection auto `agent_name` dans `run()` ; hook `onInferenceBypass` |
| `src/agent_control.nim` | Commande `set config.autonomyenabled` ; commande `mission` (stub) |
| `src/autonomous_harness/mission_manager.nim` | **Nouveau** — gestion de missions avec priorité, récurrence, persistance |
| `src/memory/context_composer.nim` | **Nouveau** — composition de contexte avec budget tokens dynamique |
| `src/autonomous_harness/autonomy_engine.nim` | **Nouveau** — boucle autonome, hooks, décomposition |
| `src/tools/builtin/mission_tool.nim` | **Nouveau** — 6 outils builtin pour la gestion des missions |
| `src/tools/builtin.nim` | Export de `mission_tool` |
| `src/utils/daemon.nim` | **Nouveau** — `daemonize()` sous `-d:withDaemon` (POSIX) |
| `src/nimagent.nim` | Export de `utils/daemon` |

---

*Documentation générée le 2026-05-17 pour le système d'autonomie de nimagent.*
