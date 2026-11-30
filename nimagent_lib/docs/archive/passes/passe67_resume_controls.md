# Passe 67 - HTTP/UI Resume Controls

## Objectif
Permettre à un utilisateur de visualiser l'état d'une mission longue suspendue et de demander manuellement la reprise de l'exécution (via `resume`), sans introduire de moteur de planification autonome en arrière-plan.

## Architecture

1. **Endpoints API** :
   - `GET /mission/current` : Retourne l'état courant de la mission (`hasActiveMission`, `currentStepId`, `resumeStatus`, etc.). Cet endpoint ne diffuse pas de contextes bruts.
   - `POST /mission/resume` : Déclenche la vérification du token de session via `validateResumeToken`. L'action se contente de restaurer l'état (prêt à reprendre la main lors d'une prochaine validation ou appel API). Le plan n'est pas exécuté automatiquement par cette API, elle ne fait que valider la demande de reprise.
   - `POST /mission/cancel` : Permet d'annuler localement la mission en cours sans effacer l'historique ou la mémoire personnelle persistée.

2. **Frontend** :
   - Ajout d'un panneau `Mission Resume` sous le `Mission Plan`.
   - Affichage synthétique : statut de reprise (`resumeStatus`), étapes terminées/bloquées et actions d'annulation ou de reprise via de simples boutons non destructifs.

3. **Garanties et Points exclus (Ce qu'il ne faut PAS faire)** :
   - Pas de `auto-resume on boot` ni de `execute all remaining steps`. La reprise via le bouton Resume signale simplement au système qu'il est "Ready", mais la validation explicite d'une approbation doit toujours passer par le panneau Approvals.
   - Pas de `background worker` ou `scheduler` : Le cycle est bloquant et contrôlé à 100 % via HTTP ou actions explicites.

## Tests
- `tests/test_http_mission_resume.nim` : Simule et valide le `GET /mission/current`, le `POST /mission/resume` et les refus d'accès pour jeton de reprise invalide/expiré ou incohérent (`test_http_resume_rejects_plan_hash_mismatch`).
- `tests/test_front_resume_static.nim` : Vérifie statiquement l'ajout du panneau et l'absence radicale de boutons magiques type "Promote everything".
