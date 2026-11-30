# Passe 66 - Long Task Resume Tokens

## Objectif
Permettre la reprise d'une mission longue ou d'un plan complexe d'agent, bloquée par exemple pour une demande d'approbation (`requiresApproval == true`), après un redémarrage du processus hôte. Le système garantit qu'aucune permission technique ne soit sur-accordée à la restauration : le plan reprend exactement là où il s'est arrêté.

## Architecture

L'architecture s'appuie sur le composant `mission_resume.nim` et la refonte des serializers JSON liés à `SessionStore` :

1. **PersistedMissionExecution** : Objet conteneur incluant le Plan, le `MissionExecutionState`, les `pendingApprovals` actuels et le jeton de reprise `MissionResumeToken`.
2. **MissionResumeToken** : Une empreinte cryptographique du plan (`planHash`) et de l'état d'exécution (`executionStateHash`) pour s'assurer que le fichier sur le disque n'a pas été corrompu ou modifié manuellement afin d'esquiver une étape ou de modifier la payload d'un jeton de validation.
3. **Save/Restore** : Les actions asynchrones du `AssistantDaemon` persistées via `session_store.nim` stockent cet état dynamiquement au moment de leur suspension.
4. **Validation Sécurisée (`validateResumeToken`)** : Le système vérifie que :
   - Le token de reprise n'a pas expiré (par défaut 24h).
   - Les `planHash` et `executionStateHash` correspondent avec rigueur.
   - Si le jeton d'approbation d'une action "dangereuse" avait expiré au redémarrage, la reprise échoue la soumission ("sesNeedsApproval") au lieu de passer l'étape avec une permission historique.
   - Les prérequis techniques (comme l'intégrité du workspace / `PromotionPlan`) sont obligatoirement recalculés par le séquenceur et non persistés arbitrairement à `true`.

## Scénarios Validés
- `test_resume_token_created_for_blocked_plan`
- `test_resume_restores_current_step`
- `test_resume_after_restart_preserves_state`
- `test_resume_rejects_expired_approval_after_restart`

## Ce qu'il ne faut PAS faire
Cette passe met expressément un frein à l'autonomie non bornée :
- Pas de planificateur en arrière-plan autonome ("CRON" ou worker de long-running) qui reprend des tâches tout seul sans interaction (ceci est hors scope de la Passe 66).
- Un `PromotionPlan` (l'autorisation de merger au code en prod) n'est jamais sérialisé et restauré "prêt". L'agent doit le refaire.
- Les secrets ou clés API brutes ne sont pas stockées dans le token de Resume ou dans l'état métier.
