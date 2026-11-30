# Passe 105 — Background Jobs Explicit Resume Controls

## Objectif

Mettre en place un mécanisme de reprise (restart) contrôlé, sûr et exclusif pour les jobs interrompus (`bjsInterrupted`).
Aucun job ne doit être relancé silencieusement, ni via un *auto-resume*, ni via un cron/watcher, ni en lot (*resume all*).

## Conception

1.  **Geste Explicite**
    *   Le Frontend (via `web/app.js` et `web/index.html`) a été enrichi d'une Zone de **Background Jobs**.
    *   Un job qui est dans l'état `bjsInterrupted` (généralement suite à un redémarrage du processus alors que le job était en cours) affiche un badge clair "Interrupted — explicit restart required" ainsi qu'un bouton de Restart individuel.
    *   **Aucun bouton "Resume all" ou "Restart all" n'est présent.**

2.  **API HTTP de Restart**
    *   Endpoint ajouté : `POST /jobs/:id/restart`
    *   Reçoit l'ID du job (ainsi que son sessionId par validation).
    *   Ne change que l'état vers `bjsQueued` (s'il est validé) sans l'exécuter directement. Il faudra faire appel à un second geste explicite pour le passer en `bjsRunning`.

3.  **Revalidation Sécuritaire Complète (`restartBackgroundJob`)**
    Avant d'autoriser le passage de `bjsInterrupted` à `bjsQueued`, le système vérifie :
    *   Le job a-t-il le statut `bjsInterrupted` ? Si non, bloqué.
    *   La session appelante possède-t-elle ce job ?
    *   Le kind (type de job) est-il bénin ? (seuls `bjkProjectRescan`, `bjkInvalidateStaleViews`, `bjkBuildProjectRag`, `bjkGenerateArchitectureReport` et `bjkExportMissionTrace` sont supportés. Les injections `bjkPromotePatch` etc. sont bloquées).
    *   Le `ProjectWorkspace` est-il encore attaché à la session en cours si l'opération le nécessite ?
    *   Les permissions du job ne contiennent-elles aucune opération non `read-only` ? (`patch_files`, `approve_promotions`, `run_commands` rejetées).

    Si n'importe laquelle de ces vérifications échoue :
    *   Le statut du job passe définitivement en `bjsBlockedByPolicy`.
    *   Des alertes/warnings sont ajoutées pour audit.

## Fichiers Modifiés et Ajoutés

*   **Ajoutés**
    *   `tests/test_background_job_resume_controls.nim`
    *   `tests/test_http_background_job_resume_controls.nim`
    *   `tests/test_front_background_job_resume_static.nim`
    *   `docs/architecture/passe105_background_job_resume_controls.md`

*   **Modifiés**
    *   `src/assistant/background_job_executor.nim` : implémentation de `restartBackgroundJob`.
    *   `src/assistant/assistant_http_server.nim` : ajout de l'endpoint `POST /jobs/:id/restart`.
    *   `web/index.html` : ajout de la zone `#zone-jobs`.
    *   `web/app.js` : logique d'appel de `/jobs/list` et création des boutons `[Restart]`.
