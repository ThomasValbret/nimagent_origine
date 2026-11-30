# BACKGROUND_JOBS_API — Référence de l'API Background Jobs

> **Source** : `src/assistant/background_jobs.nim`, `src/assistant/background_job_store.nim`, `src/assistant/background_job_executor.nim`
> **Exemple** : `examples/ex08_background_jobs.nim`
> **Contrat** : API asynchrone d'exécution de tâches secondaires de maintenance.

---

## Vue d'ensemble

L'API `BackgroundJobs` gère l'exécution asynchrone hors-thread principal de tâches de maintenance, telles que la ré-indexation RAG, le rescan du workspace ou la génération de rapports d'architecture. Les tâches sont limitées en nombre par session pour éviter l'épuisement des ressources.

---

## Types

### `BackgroundJobKind`
Type de tâche en arrière-plan.
```nim
type BackgroundJobKind* = enum
  bjkProjectRescan,              ## Rescan des fichiers du workspace
  bjkInvalidateStaleViews,       ## Invalidation des vues de contexte obsolètes
  bjkBuildProjectRag,            ## Reconstruction complète de l'index RAG
  bjkGenerateArchitectureReport, ## Génération asynchrone du rapport d'architecture
  bjkExportMissionTrace          ## Export de la trace d'audit de la mission
```

### `BackgroundJobStatus`
État d'avancement d'un job.
```nim
type BackgroundJobStatus* = enum
  bjsQueued,           ## En attente d'exécution
  bjsRunning,          ## En cours d'exécution
  bjsInterrupted,      ## Interrompu par un événement externe
  bjsCompleted,        ## Terminé avec succès
  bjsFailed,           ## Échoué
  bjsCancelled,        ## Annulé explicitement par l'utilisateur
  bjsBlockedByPolicy   ## Bloqué par la politique de sécurité
```

### `BackgroundJobPermission`
Permissions requises pour l'exécution d'un job.
```nim
type BackgroundJobPermission* = enum
  bjpReadProject,        ## Autorise la lecture du workspace
  bjpReadTrace,          ## Autorise la lecture de la trace d'audit
  bjpWriteLocalReport,   ## Autorise l'écriture de rapports locaux
  bjpUseProvider         ## Autorise l'accès au fournisseur LLM
```

### `BackgroundJob`
Objet décrivant une tâche en arrière-plan.
```nim
type BackgroundJob* = object
  id*: string
  kind*: BackgroundJobKind
  sessionId*: string
  createdAt*: string
  startedAt*: string
  finishedAt*: string
  status*: BackgroundJobStatus
  maxSteps*: int
  permissions*: set[BackgroundJobPermission]
  warnings*: seq[string]
  resultSummary*: string
  ignoredPayloadFields*: seq[string]
  policyDecision*: string
  projectBoundaryChecked*: bool
  readOnly*: bool
  promotionAttempted*: bool
  approvalCreated*: bool
  runCommandAttempted*: bool
  modelSuitabilityChecked*: bool
```

---

## Procédures

### `newBackgroundJobStore`
Instancie un magasin en mémoire pour la gestion des jobs.
```nim
proc newBackgroundJobStore*(): BackgroundJobStore
```

### `enqueueJob`
Ajoute une tâche à la file d'attente pour une session.
```nim
proc enqueueJob*(
  store: BackgroundJobStore, 
  kind: BackgroundJobKind, 
  sessionId: string, 
  maxSteps = 100, 
  ignoredFields: seq[string] = @[]
): BackgroundJob
```
*Exceptions* : Lève une `ValueError` si la limite de jobs actifs par session (50) est atteinte.

### `getJob`
Récupère un job par son identifiant unique.
```nim
proc getJob*(store: BackgroundJobStore, id: string): BackgroundJob
```
*Exceptions* : Lève une `ValueError` si l'identifiant n'existe pas.

### `cancelJob`
Annule un job à l'état `bjsQueued` ou `bjsRunning`.
```nim
proc cancelJob*(store: BackgroundJobStore, id: string)
```

---

## Invariants de Sécurité

1. **Permissions Strictes** : Chaque tâche possède un jeu de permissions calculé automatiquement par `getPermissionsForKind`. Si l'environnement de sécurité restreint l'une de ces permissions, le statut passe directement à `bjsBlockedByPolicy`.
2. **Absence d'effets système majeurs** : Aucun job en arrière-plan n'a le droit de modifier le code (`readOnly` est toujours `true`). La promotion de correctifs ou l'exécution de commandes système arbitraires (`runCommandAttempted`) sont impossibles dans ce thread asynchrone.

---

## APIs rugueuses identifiées — Passe 112

- La fonction `executeBackgroundJob` (dans `background_job_executor.nim`) requiert le passage d'un daemon complet (`AssistantDaemon`). Cela couple fortement la couche de maintenance asynchrone avec le serveur démon.
- Le magasin `BackgroundJobStore` est purement en mémoire. Les jobs ne survivent pas à un redémarrage, contrairement aux sessions (`session_store.nim`).
