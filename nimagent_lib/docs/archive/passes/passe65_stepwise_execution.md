# Passe 65 - Step-by-step Controlled Execution

## Objectif
La Passe 65 vise à transformer l'exécution monolithique du planificateur (qui exécutait tout d'un coup) en un moteur itératif et contrôlable étape par étape, nommé `PlanStepRunner` (ou `MissionPlanExecutor`).

## Architecture du Moteur (`mission_plan_executor.nim`)
Ce composant ne remplace pas le ContextualSafetyRuntime, mais agit comme un séquenceur au-dessus de celui-ci (ou l'invoque).
- **`MissionExecutionState`** : Un état qui garde la trace de l'étape courante (`currentStepIndex`), des étapes terminées (`completedStepIds`), bloquées, et des demandes d'approbations en attente (`pendingApprovalIds`).
- **`nextExecutableStep`** : Trouve la prochaine étape du plan qui n'est ni complétée ni ignorée, à condition que le moteur ne soit pas en état "arrêté" (`stopped = true`).
- **`executePlanStep`** : Tente d'exécuter une seule étape.

### Logique d'Approbation et Sécurité
Le séquenceur possède les propriétés suivantes pour garantir la sécurité systémique :
1. **Ne saute jamais une approbation** : Si une étape possède `requiresApproval == true`, elle vérifie systématiquement la présence d'un jeton `ApprovalToken` valide via `checkApprovalToken`.
2. **N'outrepasse pas le ContextualSafetyRuntime** : L'existence d'un jeton d'approbation ne donne pas les pleins pouvoirs (comme `allowPromotion = true` globalement). Le jeton est local à l'étape (`promote_patch`), et l'action ne s'exécute que si les barrières techniques (sandbox OK, promotionPlan ready, etc.) sont aussi réunies (`isPromotionPlanReady`).
3. **Refus de Token Invalide** : Un jeton pour un test sandbox (`run_sandbox_test`) est rejeté si l'étape en cours nécessite une promotion (`promote_patch`).

## Tests Emblématiques
Des tests ciblés ont été écrits pour vérifier ce comportement :
- Le StepExecutor s'arrête net sur une étape `pskAskUserApproval` et génère l'ApprovalRequest correspondante, tout en mettant à jour le statut du plan (Bloqué).
- Si l'utilisateur fournit un token d'approbation et que la promotion est techniquement prête, le jeton est consommé une et une seule fois, et l'étape passe à l'état Complétée.
- S'il y a un token mais que le plan de promotion n'est pas prêt, le moteur bloque la promotion (arrêt sécurisé).

## Consommation du Token
Afin de ne pas gâcher un jeton valide si une erreur technique survient *après* validation (ex. le hash du workspace a changé pendant la revue humaine), le séquenceur pourrait ne pas consommer le jeton si la faille vient d'une pré-condition technique non remplie, mais le consommer s'il est formellement injecté dans le runtime. C'est le design privilégié.
