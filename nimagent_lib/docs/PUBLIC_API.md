# Public API Facade — Référence de la Surface Publique Stable

Le module principal de `nimagent_lib` expose une façade unifiée et sécurisée via l'import unique :

```nim
import nimagent
```

Cette façade a été conçue pour masquer les mécanismes internes complexes (démons, validateurs, sandbox de promotion, gestionnaires de session) tout en exposant des capacités bornées et sécurisées (« read-only by default »).

---

## 1. Cycle de vie de l'Assistant

### `AssistantOptions`
Options de configuration minimales et sûres pour initialiser un nouvel assistant.

```nim
type
  AssistantOptions* = object
    sessionId*: string         ## Identifiant unique de session
    workspaceRoot*: string     ## Répertoire racine du workspace
    providerName*: string      ## Fournisseur LLM (ex: "mock", "lmstudio", "openai", "gemini", "anthropic")
    modelName*: string         ## Nom du modèle cible
    memoryEnabled*: bool       ## Activer la mémoire persistante
    maxMissionSteps*: int      ## Plafond maximal d'étapes par mission
```

### `newAssistant` (Sync)
Crée et initialise une instance d'assistant de manière synchrone.

```nim
proc newAssistant*(options: AssistantOptions): AssistantHandle
```

### `close` (Sync)
Ferme proprement l'assistant et sauvegarde les banques de données mémoires actives sur le disque.

```nim
proc close*(assistant: AssistantHandle)
```

---

## 2. Conversation

### `chat` (Async)
Envoie un message à l'assistant et récupère une réponse textuelle filtrée par les règles de sécurité.

```nim
proc chat*(assistant: AssistantHandle, message: string): Future[ChatResponse]
```

### `ChatResponse`
```nim
type
  ChatResponse* = object
    output*: string          ## Texte retourné par l'assistant
    warnings*: seq[string]   ## Avertissements de sécurité ou de conformité
```

---

## 3. Mémoire Explicite

La mémoire de l'assistant passe systématiquement par des barrières de contrôle (`MemoryWriteGate` et `MemoryCommitAdapter`). Aucune écriture directe n'est permise pour empêcher la fuite de secrets ou d'instructions hostiles.

### `remember` (Async)
Enregistre un élément d'information dans la mémoire personnelle de l'assistant.

```nim
proc remember*(assistant: AssistantHandle, content: string): Future[MemoryWriteResult]
```

### `searchMemory` (Async)
Effectue une recherche sémantique dans la mémoire personnelle de l'assistant.

```nim
proc searchMemory*(assistant: AssistantHandle, query: string): Future[seq[MemorySearchResult]]
```

### Types associés
```nim
type
  MemoryWriteResult* = object
    success*: bool
    memoryId*: string
    warnings*: seq[string]

  MemorySearchResult* = object
    content*: string
    kind*: string
    scope*: string
    tags*: seq[string]
```

---

## 4. Gestion de Projets Locaux (Lecture seule)

L'accès aux projets locaux est rigoureusement borné par la politique de sécurité du workspace. Les écritures directes sont interdites via la façade publique.

### `attachProjectReadonly` (Sync)
Attache un répertoire de projet existant à l'assistant et effectue un scan initial synchrone.

```nim
proc attachProjectReadonly*(assistant: AssistantHandle, rootPath: string): ProjectHandle
```

### `ProjectHandle`
```nim
type
  ProjectHandle* = object
    sessionId*: string
    rootPath*: string
```

---

## 5. RAG de Projet (Retrieval Augmented Generation)

Le RAG de projet permet à l'assistant d'obtenir des indices contextuels sur le code source. Par mesure de sécurité, tous les indices retournés sont explicitement marqués non canoniques et inutilisables comme preuves de validation pour un patch de code.

### `buildProjectRag` (Async)
Construit l'index RAG asynchrone pour le projet spécifié.

```nim
proc buildProjectRag*(assistant: AssistantHandle, project: ProjectHandle): Future[ProjectRagBuildResult]
```

### `searchProjectRag` (Async)
Recherche dans l'index RAG.

```nim
proc searchProjectRag*(assistant: AssistantHandle, project: ProjectHandle, query: string): Future[seq[ProjectRagHint]]
```

### Types associés
```nim
type
  ProjectRagBuildResult* = object
    success*: bool
    chunksCount*: int

  ProjectRagHint* = object
    relativePath*: string
    preview*: string
    nonCanonical*: bool       ## Toujours true
    usableAsEvidence*: bool   ## Toujours false
```

---

## 6. Rapport d'Architecture

Génère une analyse structurelle globale en lecture seule du workspace.

### `generateArchitectureReport` (Async)
```nim
proc generateArchitectureReport*(assistant: AssistantHandle, project: ProjectHandle): Future[ArchitectureReportResult]
```

### `ArchitectureReportResult`
```nim
type
  ArchitectureReportResult* = object
    generated*: bool
    reportId*: string
    markdownContent*: string
```

---

## 7. Débogage & Dry-run de Patchs

La façade publique n'expose aucune procédure de promotion de code (`promote`, `finalizePromotion`, `approveAndPromote`). Tout processus de modification s'arrête strictement à l'étape du Dry-run en sandbox locale.

### `runDebugDryRun` (Async)
Propose et valide un correctif en sandbox isolée pour un objectif donné sans altérer le workspace réel.

```nim
proc runDebugDryRun*(assistant: AssistantHandle, project: ProjectHandle, objective: string): Future[DebugDryRunResult]
```

### `DebugDryRunResult`
```nim
type
  DebugDryRunResult* = object
    proposal*: string
    reviewDecision*: string
    sandboxResult*: string
    testSummary*: string
    promotionReadiness*: string
    warnings*: seq[string]
```

---

## 8. Boucle de Mission Bornée (MissionLoop)

### `runSafeSteps` (Async)
Exécute une séquence d'étapes stratégiques pas-à-pas pour atteindre un objectif. Le nombre d'étapes est plafonné par `maxSteps` et borné par la configuration globale de sécurité.

```nim
proc runSafeSteps*(assistant: AssistantHandle, objective: string, maxSteps: int): Future[SafeMissionResult]
```

### `SafeMissionResult`
```nim
type
  SafeMissionResult* = object
    stopReason*: string
    completedSteps*: seq[string]
    blockedStep*: string
    warnings*: seq[string]
```

---

## 9. Background Jobs (Tâches secondaires)

Les tâches secondaires autorisées sont strictement limitées par l'énumération `SafeJobKind` (pas de commande arbitraire ni de payload personnalisable).

### `SafeJobKind`
```nim
type
  SafeJobKind* = enum
    sjProjectRescan,               ## Rescanne le workspace
    sjInvalidateStaleViews,        ## Invalide les vues de contexte expirées
    sjBuildProjectRag,             ## Construit/reconstruit l'index RAG
    sjGenerateArchitectureReport,  ## Génère le rapport d'architecture
    sjExportMissionTrace           ## Exporte la trace d'audit
```

### Procédures de Jobs (Sync & Async)
```nim
proc enqueueSafeJob*(assistant: AssistantHandle, kind: SafeJobKind): PublicBackgroundJob  # Sync
proc listJobs*(assistant: AssistantHandle): seq[PublicBackgroundJob]                     # Sync
proc restartInterruptedJob*(assistant: AssistantHandle, jobId: string): PublicBackgroundJob # Sync
proc cancelJob*(assistant: AssistantHandle, jobId: string): PublicBackgroundJob          # Sync

proc startJob*(assistant: AssistantHandle, jobId: string): Future[PublicBackgroundJob]      # Async
```

### `PublicBackgroundJob`
```nim
type
  PublicBackgroundJob* = object
    id*: string
    kind*: string
    status*: string
    resultSummary*: string
    warnings*: seq[string]
```

---

## 10. Traces d'Audit

### `exportLastTrace` (Sync)
Exporte l'historique complet d'exécution de la mission de l'assistant. Les secrets (.env, jetons d'accès) et informations hautement sensibles sont automatiquement censurés (`redacted: true`).

```nim
proc exportLastTrace*(assistant: AssistantHandle): TraceExportResult
```

### `TraceExportResult`
```nim
type
  TraceExportResult* = object
    content*: string
    redacted*: bool
```

---

## 11. Gestion des Erreurs

La façade publique unifie les exceptions internes en levant une exception unique `NimAgentPublicError` contenant un code d'erreur clair `PublicErrorKind`.

```nim
type
  PublicErrorKind* = enum
    pekInvalidConfiguration,      ## Problème de configuration LLM ou workspace
    pekProviderUnavailable,       ## Le fournisseur LLM ne répond pas
    pekModelBlocked,              ## Le modèle manque de capacités pour la tâche
    pekProjectNotAttached,        ## Opération de projet appelée sans projet attaché
    pekProjectBoundaryViolation,  ## Tentative d'accès hors du projet
    pekMemoryRejected,            ## Écriture mémoire bloquée par la grille de sécurité
    pekApprovalRequired,          ## Action requérant une confirmation humaine
    pekStaleEvidence,             ## Preuve obsolète (fichiers modifiés)
    pekBlockedByPolicy,           ## Message bloqué par les filtres de sécurité
    pekJobNotFound,               ## Tâche en arrière-plan inconnue
    pekInvalidJobState,           ## Transition d'état de tâche invalide
    pekInternalFailure            ## Erreur système non classifiée
```
