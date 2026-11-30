# Migration depuis l'API Interne — Guide pour les Utilisateurs Avancés

Ce guide explique comment mettre à jour vos projets pour utiliser la nouvelle façade publique stable de `nimagent_lib` au lieu des modules internes de `src/*`.

---

## 1. Pourquoi migrer ?

Auparavant, la construction d'un assistant nécessitait d'importer manuellement de nombreux modules (démon, gestionnaire de session, providers, grilles de sécurité) et d'instancier de multiples objets mutables. Cette approche présentait deux risques majeurs :
1. **Fuite de privilèges** : Accès accidentel aux mécanismes de promotion de code (`promotePatch`), d'exécution brute dans le shell, ou contournement des filtres mémoires.
2. **Instabilité** : Les types et les structures internes de `src/assistant/` évoluent fréquemment.

La façade publique `import nimagent` résout cela en fournissant des objets opaques (`AssistantHandle`, `ProjectHandle`) et en encapsulant les barrières de sécurité de manière transparente.

---

## 2. Remplacement des imports

Remplacez l'ensemble de vos imports fragmentés par un seul import standard :

```diff
- import src/assistant/assistant_daemon
- import src/assistant/assistant_config
- import src/providers/openai_compatible
- import src/memory/personal_memory_store
+ import nimagent
```

---

## 3. Remplacement des types d'orchestration

### Instanciation de l'Assistant
Le démon asynchrone est maintenant encapsulé. Vous ne gérez plus manuellement les dépendances d'exécution `AssistantExecutionDeps`.

**Avant :**
```nim
let provider = newOpenAIProvider(apiKey, "gpt-4o")
let deps = AssistantExecutionDeps(provider: some(provider))
let config = getDefaultAssistantConfig()
let daemon = newAssistantDaemon(deps, config)
```

**Après (avec la façade) :**
```nim
let options = AssistantOptions(
  sessionId: "session_123",
  workspaceRoot: "/path/to/workspace",
  providerName: "openai",
  modelName: "gpt-4o",
  memoryEnabled: true
)
let assistant = newAssistant(options)
```

---

## 4. Remplacement des opérations sur les projets

Les objets `ProjectWorkspace` ne doivent plus être manipulés directement afin de préserver leur état en lecture seule.

**Avant :**
```nim
var ws = initProjectWorkspace("session_123", "/path/to/project")
scanProjectWorkspace(ws)
daemon.projectWorkspace = some(ws)
```

**Après :**
```nim
let project = attachProjectReadonly(assistant, "/path/to/project")
```

---

## 5. Alignement de la Cohérence Sync/Async

Un certain nombre de routines internes avaient des comportements asynchrones ou synchrones inconsistants. L'API publique applique des contrats stricts :

- **Synchrone (Local)** : Tout ce qui relève de l'inspection locale ou de la configuration simple ne renvoie pas de `Future`.
  - `newAssistant`
  - `close`
  - `attachProjectReadonly`
  - `enqueueSafeJob`, `restartInterruptedJob`, `cancelJob`, `listJobs`
  - `exportLastTrace`
- **Asynchrone (Réseau/Modèle/Sandbox)** : Tout appel au LLM, aux bases de données ou à la sandbox s'effectue via un `Future` asynchrone.
  - `chat`
  - `remember`, `searchMemory`
  - `buildProjectRag`, `searchProjectRag`
  - `generateArchitectureReport`
  - `runDebugDryRun`
  - `runSafeSteps`
  - `startJob`

**Exemple de migration pour le démarrage d'un job :**
```nim
# Avant (parfois synchrone/asynchrone confus)
let job = startBackgroundJob(store, jobId)

# Après (enqueue est sync, start est async)
let pendingJob = enqueueSafeJob(assistant, sjBuildProjectRag)
let finalJob = await startJob(assistant, pendingJob.id)
```

---

## 6. Préservation de l'API Interne

Les contributeurs et développeurs du noyau du framework peuvent toujours accéder directement aux modules internes de bas niveau (ex: `src/assistant/assistant_daemon.nim`) pour concevoir de nouvelles fonctionnalités ou étendre le runtime. Cependant, la happy-path de développement pour les utilisateurs finaux du SDK doit strictement s'appuyer sur la façade `nimagent`.
