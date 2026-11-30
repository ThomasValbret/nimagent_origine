# Passe 104 — Background Jobs Persistence / Resume

## Objectif
Permettre la persistance des tâches en arrière-plan (`Background Jobs`) au niveau de la session locale, et orchestrer de manière sécurisée leur restauration après un redémarrage (restart) du daemon ou un crash. 

## Statut d'Interruption
Un nouveau statut a été introduit : `bjsInterrupted`.
Si un job était en cours d'exécution (`bjsRunning`) lors d'un crash ou d'un arrêt de la session, il est restauré avec ce statut. Un job interrompu ne relance **jamais** son exécution automatiquement. L'utilisateur ou le système doit explicitement demander un redémarrage (`restart`).

## Règles de Restauration
- **bjsQueued** : Restauré tel quel, mais ne démarre pas automatiquement.
- **bjsRunning** : Converti en `bjsInterrupted` avec un warning de sécurité indiquant l'interruption.
- **bjsCompleted / bjsCancelled / bjsFailed** : Restaurés tels quels. Les résultats sont conservés.
- **Auto-run / Scheduler / Retry** : Absolument interdits. Aucun exécuteur ne tourne ou ne se relance de lui-même sans appel HTTP/UI explicite.

## Persistance et Redaction
Le module `background_job_persistence.nim` sérialise les jobs en format JSON associé au `SessionStore`.
Il effectue un nettoyage de sécurité en amont :
- **Ne sauvegarde jamais** : Les contenus des fichiers lus, les clés API, les chemins complets vers les sandboxes ou les diffs complets.
- **Redaction** : Toutes les occurrences explicites de clés d'API (ex: `API_KEY`) ou de sandbox (`/tmp/nimagent_sandbox_...`) contenues dans le `resultSummary` et les `warnings` sont masquées par un tag `[REDACTED]`.

## Sécurité à la Restauration
Lorsqu'un payload JSON potentiellement altéré ou compromis est lu du disque :
- Les champs non autorisés (comme un `bjkPromotePatch` malicieux injecté en externe) sont détectés.
- Si le type du job n'est pas reconnu ou non approuvé par les contraintes, le job est automatiquement dégradé en `bjkProjectRescan` inoffensif et son statut forcé à `bjsBlockedByPolicy`.
- Toute présence des flags de permissions hostiles (`promotionAttempted`, `runCommandAttempted`) à l'état `true` provoque également le blocage immédiat (`bjsBlockedByPolicy`).

## API et Utilisation
- L'API REST (`GET /jobs/list` et `GET /jobs/:id`) intègre de manière transparente ces jobs restaurés et persistants.
- Les interfaces frontends peuvent utiliser l'indicateur `bjsInterrupted` pour afficher un badge "Interrupted — explicit restart required".

## Fichiers Impliqués
- `src/assistant/background_job_persistence.nim` (Nouveau)
- `src/assistant/background_jobs.nim` (Mis à jour)
- `src/assistant/assistant_session_manager.nim` (Mis à jour)
- `tests/test_background_job_persistence.nim`
- `tests/test_background_job_resume_after_restart.nim`
- `tests/test_http_background_job_persistence.nim`
