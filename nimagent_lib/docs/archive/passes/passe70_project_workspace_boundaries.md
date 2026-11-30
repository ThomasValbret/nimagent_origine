# Passe 70 - Project Workspace Boundary Enforcement

## Objectif
Assurer que l'assistant ne peut utiliser ses outils de lecture, d'analyse ou d'exécution qu'à l'intérieur de la racine du projet sélectionné par l'utilisateur. Toute tentative d'accéder à des fichiers hors de ce périmètre doit être bloquée de manière proactive et déterministe, indépendamment des prompts LLM.

## Architecture

Le `ProjectWorkspacePolicy` est le composant central qui traduit un `ProjectWorkspace` indexé en un vérificateur de permissions runtime :

- **`ProjectWorkspacePolicy`** : stocké dans `src/assistant/project_workspace_policy.nim`. Offre `validateProjectToolPath` pour valider chaque chemin de fichier contre la racine du projet et ses règles d'ingestion.
- **Intégration `ContextPolicy`** : La `ProjectWorkspacePolicy` est stockée sous forme de composant `Option` dans la `ContextPolicy` de `ContextualSafetyConfig`.
- **Validation `LazyToolHarness`** : Avant qu'un outil de lecture ou d'exécution ne s'exécute, il vérifie le paramètre "path" ou "root". Si la `projectBoundary` est active, le chemin fourni est confronté à la politique. S'il est refusé, l'outil échoue avec `ctsDenied` et renvoie une erreur d'accès au LLM.

## Flux de données
1. **Création du Daemon** : Lors de l'instanciation de la mission ou de la restauration de session, le `projectWorkspace` est injecté dans le `runDeps` et une `ProjectWorkspacePolicy` y est rattachée.
2. **Construction de l'Adapter** : `assistant_runtime_adapter` transmet la politique au `ContextualSafetyConfig`.
3. **Execution des Outils** : Lors d'un appel `runTool` dans `LazyToolHarness`, la politique est évaluée. Les requêtes pour des fichiers `.env` ou se situant hors du répertoire de travail renvoient une erreur.

## Fichiers modifiés ou créés
- `src/assistant/project_workspace_policy.nim` (Nouveau)
- `src/contextual_safety_runtime/core/context_types.nim`
- `src/contextual_safety_runtime/context/lazy_tool_harness.nim`
- `src/contextual_safety_runtime/runtime/context_tool_bridge.nim`
- `src/assistant/assistant_mode_executor.nim`
- `src/assistant/assistant_runtime_adapter.nim`
- `src/assistant/assistant_daemon.nim`
- `tests/test_project_workspace_policy.nim` (Nouveau)
- `tests/test_project_context_tool_boundaries.nim` (Nouveau)
