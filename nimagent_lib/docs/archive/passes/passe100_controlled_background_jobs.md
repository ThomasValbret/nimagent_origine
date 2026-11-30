# Passe 100 — Controlled Background Jobs v0

## Concept

L'objectif de cette passe est d'introduire des **Controlled Background Jobs** (tâches locales différées et répétables). Ces jobs ne sont pas des agents autonomes ou cachés, mais des missions strictement bornées, visibles, arrêtables et auditées. 

Ces jobs permettent d'automatiser des processus redondants et lourds, sans pour autant exposer le système à des risques d'exécution non supervisée ou d'altération de code.

## Architecture

Le système s'articule autour de trois modules principaux :

1. **`background_jobs.nim`** : Définit les types primitifs (`BackgroundJob`, `BackgroundJobKind`, `BackgroundJobStatus`, `BackgroundJobPermission`). Il encrypte statiquement les invariants de sécurité en ne listant **que** des jobs explicitement non-destructifs.
2. **`background_job_store.nim`** : Fournit le `BackgroundJobStore`, un gestionnaire en mémoire (pour la v0) permettant l'ajout (enqueue), la liste, la récupération et l'annulation de jobs.
3. **`assistant_http_server.nim`** : Expose les endpoints HTTP pour permettre à l'UI/CLI d'interagir avec la file d'attente.

### Endpoint HTTP

- `POST /jobs/create` : Crée un nouveau job. Le payload ne peut contenir que des directives générales (`kind` et `sessionId`), ignorant toute tentative d'injection dangereuse (`runCommand`, `allowPromotion`, etc.).
- `GET /jobs/list` : Liste les jobs (optionnellement filtrés par session).
- `GET /jobs/:id` : Récupère les détails d'un job spécifique.
- `POST /jobs/:id/cancel` : Annule un job en attente ou en cours.

## Sécurité & Invariants

Pour garantir un contrôle absolu :

1. **Interdiction structurelle** : Des actions comme `bjkPatchProject`, `bjkPromotePatch` ou `bjkRunCommand` ne sont **pas définies**. Tenter de les créer provoque une erreur de compilation.
2. **Pas de modification** : Un job ne modifie jamais les fichiers sources du projet. Ses permissions (`bjpReadProject`, `bjpWriteLocalReport`) limitent son champ d'action au contexte local, à l'export de trace et à la lecture de l'état du système.
3. **Audit transparent** : Les jobs génèrent des logs et une trace. Leurs permissions sont définies à la création et ne peuvent pas être outrepassées dynamiquement.
4. **Pas d'autonomie non-sollicitée** : Les jobs ne se planifient pas eux-mêmes (pas de cron ni de watcher filesystem dans la v0). L'exécution est explicite.

## Intégration Cockpit

Le Cockpit disposera d'une interface dans la section "Diagnostics / Advanced" pour afficher la file d'attente :
- État des jobs (queued, running, completed, failed, cancelled).
- Boutons d'action pour lancer les tâches sûres (`Rescan project`, `Build RAG index`, `Generate architecture report`, `Export trace`) et annuler un job actif.
- Absence formelle de boutons permettant des opérations autonomes dangereuses (`Auto fix`, `Run forever`).
