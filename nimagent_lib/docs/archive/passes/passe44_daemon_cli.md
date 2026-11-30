# Passe 44 : Assistant Daemon CLI minimal

La Passe 44 introduit une boucle de traitement continue très basique (`AssistantDaemon`), permettant d'utiliser l'Assistant dans un flux conversationnel (REPL) interactif avec l'utilisateur, tout en conservant l'intégrité de son architecture sous-jacente.

## Objectif

Le but n'est pas de construire un ordonnanceur de tâches complexes (scheduler), ni d'introduire des threads de fond autonomes. Il s'agit uniquement de fournir une enveloppe conversationnelle (`exemples/assistant_daemon_cli.nim`) capable :
- D'écouter `stdin` et d'écrire sur `stdout`.
- De maintenir l'état d'un backend de mémoire (`PersonalMemoryStore`) de manière pérenne entre les tours de parole.
- De créer de manière sécurisée un nouveau `MissionWorkspace` par tour de parole (un tour = un `runId` incrémenté).

## Composants créés

1. **`src/assistant/assistant_daemon.nim`** : 
   - Expose l'objet `AssistantDaemon` qui englobe les `AssistantExecutionDeps` (le provider LLM, les bases de données de mémoire persistante) et compte les tours.
   - Fournit `processTurn(prompt)` qui délègue directement au `AssistantAsyncRunner` la classification, l'analyse et l'exécution d'une mission pour un tour de parole unique.

2. **`exemples/assistant_daemon_cli.nim`** :
   - Initialise un Provider réel (ex: Ollama) et un `PersonalMemoryStore` ("daemon_personal_memory.json").
   - Lance une boucle infinie de questions/réponses.
   - Présente un **Audit Minimal** après chaque tour (Mode détecté, nombre d'items dans le workspace éphémère, statut de l'enregistrement de la mémoire).

3. **`tests/test_assistant_daemon_smoke.nim`** :
   - S'assure que le mode stateful "Tour 1" puis "Tour 2" fonctionne bien.
   - Vérifie qu'une mémorisation au Tour 1 (ex: *Rappelle-toi que je préfère...*) se stocke bien dans la base SQLite en mémoire (`:memory:`) via la Gate.
   - Vérifie qu'au Tour 2 (ex: *Alice*), la base retourne cette information, ce qui crée une source dans le `MissionWorkspace` du Tour 2, et ce sans mélanger les workspaces.
   - S'assure que les secrets continuent à être rejetés à travers le daemon par la `MemoryWriteGate`.

## Limitations de cette passe

Comme défini dans la roadmap, le Daemon de la passe 44 a des responsabilités volontairement réduites :
- **Pas de Scheduler** : Si l'utilisateur demande "Rappelle-moi ça dans 1 heure", l'assistant n'a aucun mécanisme asynchrone pour se réveiller.
- **Pas de Promotion automatique** : Si l'assistant génère un patch, il ne s'applique pas tout seul en fond ; la boucle de retour doit demander à l'utilisateur de l'accepter (géré via le `ContextualSafetyRuntime` ou en passe de contrôle CLI plus avancée).
- **Workspaces Ephémères Indépendants** : Le Workspace est unique par *run*. Le Daemon ne gère pas encore de "Workspace partagé" ou d'historique de session persistant en tant que tel, chaque tour recommence un scope.

Cette boucle REPL valide l'opérabilité de l'architecture d'intelligence sur une séquence de tours séquentiels.
