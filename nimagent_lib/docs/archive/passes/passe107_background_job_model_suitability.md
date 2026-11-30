# Passe 107 — Job Capability + Model Suitability Integration

## Vue d'ensemble
L'objectif de cette passe est d'intégrer le système d'évaluation des capacités des modèles (`ModelSuitabilityGate`) au système de Background Jobs. Cette architecture permet de s'assurer que les tâches asynchrones ayant besoin d'un modèle d'IA qualifié ne s'exécutent pas aveuglément ou avec un modèle sous-dimensionné / hostile.

## Règles de Sécurité et de Qualification
1. **Typage des Background Jobs** :
    - Les jobs purement locaux (e.g. `ProjectRescan`, `InvalidateStaleViews`, `ExportMissionTrace`) ne requièrent aucune évaluation du modèle (`bjsdNoModelRequired`). Ils doivent pouvoir s'exécuter même en l'absence totale de provider.
    - Les jobs nécessitant un LLM (e.g. `GenerateArchitectureReport`, `BuildProjectRag` via embedding) doivent passer par la porte d'évaluation avant l'exécution.
2. **Évaluation (BackgroundJobSuitabilityDecision)** :
    - `bjsdAllow` : Le profil du modèle autorise la capacité (ex: `mcmArchitectureReport`).
    - `bjsdAllowWithWarning` : Absence de profil complet ou dégradation tolérée (e.g. indexation RAG lexicale en l'absence d'embedding qualifié).
    - `bjsdBlock` : Le modèle n'est explicitement pas autorisé à accomplir cette tâche (blocage dur via `bjsBlockedByPolicy`).
3. **Absence totale de flexibilité opportuniste** :
    - Un job ne peut **jamais** auto-switcher de modèle pour résoudre un blocage.
    - Un job ne peut **jamais** déclencher un benchmark pour se qualifier lui-même.
    - Le cockpit s'interdit d'offrir des boutons "Force start" ou "Ignore warnings".

## Architecture des Décisions
Le fichier central `background_job_suitability.nim` implémente `evaluateBackgroundJobSuitability()`. Ce composant est invoqué par le `BackgroundJobExecutor` juste avant le démarrage effectif de la tâche (le passage de l'état `bjsQueued` à `bjsRunning`).

Si la décision est `bjsdBlock`, le job passe instantanément en `bjsBlockedByPolicy` et n'est pas exécuté.
Dans le frontend, la vérification du modèle s'affiche sous forme de badge (`Model: OK`, `Model: warning`, `Model: blocked`, ou `No model required`) afin d'auditer en temps réel la posture de sécurité du job.

## Tests et Garanties
- Les tests unitaires valident le découplage entre les jobs locaux qui passent au travers sans LLM, et les jobs structurels qui échouent sans les bonnes permissions (`test_background_job_suitability.nim`).
- L'intégration avec le HTTP garantit qu'une tentative de force de `Start` sur un job inapte aboutit toujours au même statut bloqué (`test_http_background_job_model_suitability.nim`).
- Les contraintes d'interface limitent les interactions pour empêcher toute sur-automatisation du contournement des permissions.
