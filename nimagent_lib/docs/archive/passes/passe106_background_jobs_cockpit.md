# Passe 106 — Background Jobs Cockpit Integration

## Vue d'ensemble
L'intégration des Background Jobs au cockpit (l'interface locale HTML/JS) apporte une visibilité claire sur l'état du système et permet des actions ciblées et manuelles sur les tâches de fond. L'accent est mis sur la **sécurité, la lisibilité, et le refus d'automatisation**.

## Règles de Sécurité et de Design
1. **Uniquement des Jobs Sûrs** : Seuls les jobs de type "read-only" ou de création de rapports locaux (`bjkProjectRescan`, `bjkBuildProjectRag`, etc.) peuvent être créés via l'UI.
2. **Aucune Automatisation** : L'interface ne présente aucun bouton "Start All", "Retry All", "Resume All". Le frontend ne gère aucun scheduler, watcher ou auto-run.
3. **Payload Frontend Strict** : Lors de la création d'un job, le frontend n'envoie aucune donnée arbitraire sensible (`runCommand`, `allowPromotion`). Si des champs malveillants sont envoyés en essayant de contourner l'UI, ils sont filtrés par le backend et le frontend les affiche comme "Ignored Hostile Fields" pour audit.
4. **Boutons Conditionnels selon l'État** :
    - `bjsQueued` : Boutons **Start** et **Cancel** affichés.
    - `bjsRunning` : Bouton **Cancel** affiché.
    - `bjsInterrupted` : Seul le bouton **Restart** est affiché (ce qui remettra le job en *Queued* nécessitant un Start explicite ensuite).
    - `bjsCompleted` / `bjsFailed` : Aucun bouton d'action. Affichage des summaries et warnings.
    - `bjsBlockedByPolicy` : Aucun bouton de contournement, affichage en rouge du motif de blocage.

## Architecture
- **Frontend (`web/index.html` & `web/app.js`)** : 
    - Implémentation des règles conditionnelles d'affichage dans le constructeur HTML du `fetchJobs()`.
    - Boutons d'action `data-action` transmettant le jobId.
- **Backend (`src/assistant/assistant_http_server.nim`)** :
    - L'API `GET /jobs/list` enrichit sa réponse JSON avec les listes de `warnings` et `ignoredPayloadFields`.
    - Le backend demeure la seule source de vérité pour le filtrage et les actions de démarrage (`Start`, `Restart`, `Cancel`, `Create`).

## Tests Inclus
- `test_front_background_jobs_panel_static.nim` : Analyse syntaxique des fichiers JS et HTML s'assurant de l'absence de chaînes de caractères interdites comme "start all", "retry all", "run command", et la présence des éléments de contrôle attendus.
- `test_http_background_jobs_panel_flow.nim` : Simule les appels de l'interface en vérifiant les chemins nominaux, interrompus et hostiles (injection JSON au niveau HTTP API).
- `test_background_jobs_ui_state_rules.nim` : Validation des règles de pureté Nim des types de Background Jobs exposables à l'UI.
