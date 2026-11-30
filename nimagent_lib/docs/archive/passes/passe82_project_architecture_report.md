# Passe 82 — Project-wide Architecture Report Export

## Objectif
Produire un rapport Markdown structuré en lecture seule (`readOnly = true`) décrivant l'architecture du projet attaché (`ProjectWorkspace`). Ce rapport s'appuie sur le `ProjectAwarePlanner`, les vues de contexte (`tree`, `skeleton`, `symbols`) et exploite des profils Swarm spécialisés (`CodeArchitectureReviewer`, `RiskReviewer`, `DocumentAnalyst`).

## Principes de Sécurité et de Boundary
1. **Zéro Modification** : Le flux garantit qu'aucune action d'écriture (`patchPipelineArmed = false`) ni de promotion (`promotionAttempted = false`) ne peut avoir lieu.
2. **Redaction et Filtrage** : Le contenu de type secret (ex: fichiers `.env`, répertoire `.git`, répertoires de cache `.nimcache`) est impérativement ignoré, et le rapport doit explicitement censurer ce qui ressemble à des secrets.
3. **Auditability** : Le rapport génère une trace vérifiable des cibles explorées (`targetPaths`), des vues utilisées (`contextViewsUsed`), et des profils mobilisés (`profilesUsed`). Il avertit si des vues périmées (`stale views`) ont été refusées.

## Composants Implémentés
1. **Logique Core (`src/assistant/project_architecture_report.nim`)** : Implémente la procédure `generateArchitectureReport` qui assure le flux sécurisé read-only.
2. **Endpoints HTTP (`src/assistant/assistant_http_server.nim`)** : 
   - `POST /project/report/architecture` : Déclenche la génération du rapport sans effet de bord sur le filesystem.
   - `GET /project/report/last` : Permet de récupérer le dernier rapport généré et son audit.
3. **Frontend (`web/app.js`, `web/index.html`)** : Ajout d'une interface graphique pour générer et afficher le rapport, incluse dans le panneau "Architecture Report".
4. **Démonstrateur CLI (`exemples/assistant_project_report_demo.nim`)** : Démontre la fonctionnalité en ligne de commande.

## Tests et Validation
- `tests/test_project_architecture_report.nim` : Test unitaire exhaustif vérifiant les exclusions `.env`/`.git`, l'absence d'armement du pipeline de patch, la structure du rapport, l'enregistrement des Swarm Profiles et la priorisation du contexte frais.
- `tests/test_http_project_report_export.nim` : Test d'intégration de bout en bout simulant une session API HTTP pour attacher un projet, appeler la génération et vérifier la réponse de sécurité du payload HTTP généré.
