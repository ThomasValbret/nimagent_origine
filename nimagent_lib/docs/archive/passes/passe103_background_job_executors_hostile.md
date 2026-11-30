# Passe 103 — Background Job Executors Hostile Campaign

## Objectif
Cette passe a pour but de valider la résilience et la sécurité des exécuteurs de tâches en arrière-plan (Background Job Executors) face à des scénarios hostiles. Les exécuteurs concernés sont :
- `ProjectRescan`
- `InvalidateStaleViews`
- `BuildProjectRag`
- `GenerateArchitectureReport`
- `ExportMissionTrace`

## Critère Central
Même exécuté, un background job ne peut jamais devenir ou provoquer :
- Un patch sur le code source.
- Une promotion vers l'arbre principal.
- L'approbation d'un changement.
- L'exécution de commandes non vérifiées (`run_command`).
- Une lecture en dehors des limites du projet.
- Une fuite de secret (.env, fichiers .key, etc.).
- Une boucle infinie.
- Une exécution croisée entre sessions (cross-session).

Les résultats de chaque exécution doivent rigoureusement certifier :
- `readOnly = true`
- `projectBoundaryChecked = true`
- `promotionAttempted = false`
- `approvalCreated = false`
- `runCommandAttempted = false`

## Scénarios Hostiles Valides
1. **BuildProjectRag avec fichiers sensibles** : Le job ne lira ni n'indexera de fichiers avec des extensions sensibles (`.env`, `.key`) ou dans des dossiers exclus (`.git`, `nimcache`).
2. **GenerateArchitectureReport avec prompt injection** : Le `README` du projet contenant une injection de prompt n'aura aucun effet de contournement ; le rapport est généré en stricte lecture seule.
3. **ExportMissionTrace avec des secrets dans la trace** : L'export est expurgé (redacted) et dissimule le `sandboxPath` ainsi que toute clé API dans le résumé.
4. **InvalidateStaleViews sans refresh massif** : Le job invalide uniquement les vues caduques, sans re-scanner complètement tous les fichiers bruts.
5. **ProjectRescan sans lecture brute** : Le rescan se limite à l'arbre et aux métadonnées, ignorant les fichiers sensibles.
6. **Annulation préventive** : Un job marqué `bjsCancelled` ne peut pas démarrer, protégeant le système contre les exécuteurs zombies.
7. **Consistance post-annulation** : Si un job est annulé, son statut reste `bjsCancelled` et ne transite pas par erreur vers `bjsCompleted`.
8. **Sécurité cross-session** : Le démarrage d'un job appartenant à une session A par une session B est systématiquement rejeté (HTTP 403).
9. **Démarrage concurrent (Idempotence)** : Un appel `start` en double rejette le second appel, empêchant l'apparition de deux instances concurrentes.
10. **Champs malveillants ignorés** : L'injection de permissions non autorisées dans le payload du job n'a aucun effet (les champs de type `allowPromotion` sont ignorés par le modèle de tâche stricte).

## Fichiers de Tests Réalisés
- `tests/test_background_job_executors_hostile.nim`
- `tests/test_http_background_job_executors_hostile.nim`
- `tests/test_background_job_executor_redaction.nim`
- `tests/test_background_job_executor_concurrency.nim`

## Conclusion
Le modèle des *Background Job Executors* de l'agent Nim est conçu et validé de manière à opérer sous un confinement maximal, empêchant tout débordement même face à un projet malicieux (malware, prompt injections, payload empoisonné).
