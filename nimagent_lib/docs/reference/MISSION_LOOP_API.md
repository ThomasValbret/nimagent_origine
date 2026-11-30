# MISSION_LOOP_API — Référence de l'API Mission Loop & Approbations

> **Source** : `src/assistant/approval_checkpoint.nim`, `src/assistant/mission_plan.nim`, `src/assistant/mission_plan_executor.nim`
> **Exemple** : `examples/ex07_mission_loop_safe_steps.nim`
> **Contrat** : Boucle d'exécution pas-à-pas bloquante avec validation d'approbation.

---

## Vue d'ensemble

Le runtime NimAgent exécute les missions sous forme de tâches discrètes (étapes). Certaines étapes critiques (comme la promotion d'un correctif ou l'écriture de données sensibles dans la mémoire à long terme) requièrent obligatoirement une validation humaine explicite. 

L'API d'approbation gère la création des requêtes de validation, leur acceptation (générant un jeton à consommer) ou leur rejet.

---

## Types

### `ApprovalKind`
Catégorie d'action soumise à approbation.
```nim
type ApprovalKind* = enum
  akContinuePlan,          ## Autorisation de passer à l'étape suivante du plan
  akRunSandboxTest,        ## Autorisation d'exécuter des tests en Sandbox
  akApplyPatchToSandbox,   ## Autorisation d'appliquer un correctif en Sandbox
  akPromotePatch,          ## Autorisation de fusionner le patch vers le workspace
  akMemoryCommitSensitive, ## Autorisation d'écrire une mémoire sensible
  akUnknown
```

### `ApprovalStatus`
État actuel de la requête.
```nim
type ApprovalStatus* = enum
  apsPending,   ## En attente de décision humaine
  apsApproved,  ## Acceptée, jeton généré
  apsRejected,  ## Refusée explicitement
  apsExpired,   ## Expirée par dépassement de temps (TTL)
  apsConsumed   ## Jeton consommé par le runtime
```

### `ApprovalRequest`
Objet représentant la demande de validation soumise à l'utilisateur.
```nim
type ApprovalRequest* = object
  id*: string
  missionId*: string
  sessionId*: string
  planStepId*: string
  kind*: ApprovalKind
  title*: string
  rationale*: string
  riskSummary*: string
  allowedAction*: string
  forbiddenActions*: seq[string]
  createdAt*: float
  expiresAt*: float
  status*: ApprovalStatus
```

### `ApprovalToken`
Jeton d'autorisation à usage unique consommé par l'exécuteur de mission.
```nim
type ApprovalToken* = object
  tokenId*: string
  requestId*: string
  allowedAction*: string
  planStepId*: string
  expiresAt*: float
  consumed*: bool
```

---

## Procédures

### `createApprovalRequest`
Initialise une requête d'approbation d'action pour une étape donnée.
```nim
proc createApprovalRequest*(
  plan: MissionPlan,
  stepId: string,
  kind: ApprovalKind,
  rationale: string,
  sessionId: string = "",
  expirationSeconds: float = 3600.0
): ApprovalRequest
```
- **Durée par défaut** : 3600 secondes (1 heure).

### `approveRequest`
Approuve une requête en attente. Change son statut à `apsApproved` et génère un jeton unique `ApprovalToken`.
```nim
proc approveRequest*(request: var ApprovalRequest, reason = ""): ApprovalToken
```
*Exceptions* : Lève une `ValueError` si la requête n'est pas à l'état `apsPending` ou si elle a expiré.

### `rejectRequest`
Rejette une requête en attente. Change son statut à `apsRejected`.
```nim
proc rejectRequest*(request: var ApprovalRequest, reason = "")
```

---

## Invariants de la Boucle d'Exécution

1. **Isolation stricte** : Si le plan de mission contient une étape `pskAskUserApproval`, l'exécuteur s'interrompt. Il ne peut reprendre son cycle que si un `ApprovalToken` valide, non expiré et non consommé est fourni dans les dépendances (`deps.activeTokens`).
2. **Usage unique** : Un jeton consommé est marqué `consumed = true` et ne peut pas être réutilisé pour une opération ultérieure.

---

## APIs rugueuses identifiées — Passe 112

- L'objet `ApprovalRequest` contient des champs redondants (`allowedAction` string vs `kind` enum). Unifier ces deux représentations simplifierait le code.
- Les fonctions `approveRequest` et `rejectRequest` modifient l'état en place (`var request`). Cela rend le suivi d'état difficile dans une architecture asynchrone concurrente.
- Le cycle de vie d'un jeton (consommation) est géré manuellement dans le runner. Il n'y a pas d'abstraction `consume(token)` centralisée.
