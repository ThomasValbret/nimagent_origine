# Passe 71 : Project Source Picker UI / Context Views Panel

## Objectif
L'objectif de cette passe est de permettre à l'utilisateur de consulter l'arbre autorisé du projet et de demander des vues contextuelles contrôlées sur des fichiers précis, sans donner un accès complet ou non contrôlé au système de fichiers.

## Architecture & Sécurité

### Principe du moindre privilège
Le frontend ne peut pas lire directement les fichiers du disque. Il est contraint d'interagir avec les endpoints intermédiaires du backend. Ces endpoints instancient un `LazyToolHarness` configuré avec la `ProjectWorkspacePolicy` (mise en place lors de la Passe 70) pour garantir que seuls les fichiers préalablement ingérés et autorisés sont consultables.

### API Frontend-Backend
L'interaction entre l'interface utilisateur et le backend repose sur les endpoints HTTP suivants :
- `POST /project/view/skeleton` : Demande un résumé structurel du fichier (import, procs, types).
- `POST /project/view/symbols` : Demande la liste des symboles exportés et internes.
- `POST /project/view/raw-range` : Demande une portion précise du fichier bornée par `lineStart` et `lineEnd`.
- `GET /project/views/last` : Permet de récupérer la dernière vue consultée.

Tous ces points d'accès sont strictement sécurisés et bloquent toute tentative d'exfiltration de fichiers sensibles tels que `.env`, `.git/config` ou de contournement par `Path Traversal` (`../../`).

### Composants UI
- **Project Tree Selector** : Le dropdown liste uniquement les fichiers autorisés fournis par l'arbre de projet ingéré (`f.allowed == true`).
- **Context Views Panel** : Les boutons d'action déclenchent les requêtes de vue. Les résultats formatés s'accumulent (prepend) pour que l'utilisateur puisse constituer un historique visuel de ses lectures.

### Validations & Couverture
Les suites de tests (`test_http_project_context_views.nim` et `test_project_source_picker_static.nim`) garantissent que :
- L'infrastructure UI est présente et n'expose pas de fonctionnalités d'écriture non sécurisées.
- Les requêtes REST respectent les frontières du projet.
- Les vues de contexte générées renvoient des données au format JSON prévisible contenant les informations de token estimate et la lossiness.
