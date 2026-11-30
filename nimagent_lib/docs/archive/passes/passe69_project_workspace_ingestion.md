# Passe 69 : Local Project Workspace Ingestion

## Objectif
Permettre à l'assistant d'obtenir une vision contrôlée d'un projet local sans lui accorder un accès complet au disque ("full disk access"). Le système doit pouvoir cibler un répertoire, indexer de manière sécurisée les fichiers autorisés (code, documentation, configuration), et l'attacher au contexte de la session courante.

## Principes de Sécurité et Garde-fous
- **Path Traversal et Root Checking** : Le scan rejette formellement toute racine pointant vers `/`, `/root`, `/home`, ou contenant `..`.
- **Ignore par Défaut** : Les répertoires sensibles (`.git`, `nimcache`, `node_modules`, `.cache`) et les fichiers critiques (`.env`, `*.key`, `*.pem`, bases de données) sont ignorés drastiquement.
- **Lecture Lazy** : L'ingestion initiale (`scanProjectWorkspace`) ne lit pas le contenu brut complet des fichiers, elle produit uniquement un arbre qualifié (`tree summary`).
- **Isolation du ContextualRuntime** : L'attachement du projet n'arme pas automatiquement le pipeline de `patch` ni ne contourne la sécurité du runtime. Le mode en cours continue de dicter si les outils d'édition sont autorisés ou non.

## Implémentation
- **`src/assistant/project_workspace.nim`** : Définit les types et structures (`ProjectWorkspace`, `ProjectFileRef`).
- **`src/assistant/project_ingestion.nim`** : Implémente la logique de scan et le filtrage des chemins autorisés.
- **`AssistantSessionManager` / `AssistantDaemon`** : Gestion du `ProjectWorkspace` actif et injection sous forme de `ContextSeed` (`WorkspaceItem`) lors des runs LLM.
- **API HTTP et UI** : Ajout des routes `/project/attach`, `/project/current`, `/project/rescan`, `/project/tree` et implémentation du panneau "Project Workspace" sur le frontend (`web/index.html`, `web/app.js`).

## Tests et Validation
La suite `test_project_workspace.nim` (qui couvre également l'ingestion) démontre :
- Le blocage des traversées de répertoires.
- Le nettoyage des fichiers ignorés (`.env`, `key.pem`).
- L'injection réussie dans la `AssistantExecutionDeps` du `AssistantDaemon` avec un "tree summary" propre.
