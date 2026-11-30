# Passe 57 - Session Persistence & Restart Recovery

## Objectif
Le système de sessions introduit précédemment ne gardait l'état qu'en mémoire. Un redémarrage du démon (ou du serveur HTTP local) entraînait la perte de toutes les conversations actives (historique, audit de sécurité, état du workspace par tour).
La Passe 57 vise à résoudre ce problème en introduisant une persistance sur disque au format JSON sans base de données, en veillant à l'application stricte des règles de sécurité.

## Principes de Sécurité
- **Pas de stockage en clair des secrets refusés** : Le `ConversationHistory` continue de supprimer ou de "scrubber" les mots de passe et clés API qui ont été bloqués par la MemoryGate, avant leur sérialisation sur disque.
- **Pas d'élévation des privilèges** : Le fait de restaurer une session via `loadSessionStore()` ou `restoreSession()` recrée un `AssistantDaemon` avec les mêmes dépendances qu'une nouvelle session. L'historique et les résumés d'audit sont restaurés pour l'interface (`app.js` et HTTP locale), mais les droits exécutifs du `AssistantAsyncRunner` restent vierges jusqu'au lancement explicite d'une nouvelle mission ou d'un `SwarmProfile`.
- **Isolation persistante des sessions locales** : Les sessions sont enregistrées par UUID ou Nom (`sess_xxx.json`). Une suppression du fichier équivaut à un effacement de la session. Aucune authentification n'est ajoutée car le daemon est toujours perçu comme monoposte et local.

## Implémentation
- `src/assistant/session_store.nim` : Gère le mapping et l'I/O disque. Implémente `loadSessionStore`, `saveSessionStore`, `restoreSession` et `saveSession`.
- `src/assistant/assistant_session_manager.nim` : Intègre un `SessionStore`. Lors du démarrage (`newAssistantSessionManager`), le gestionnaire vérifie s'il y a des fichiers persistés et relance la boucle sans perte d'état. S'il y a des sessions, il en charge les `history`, `turnCount`, `lastWorkspaceSummary` et `lastAuditSafe`.
- `src/assistant/assistant_http_server.nim` : Modifié pour appeler `sm.store.saveSession(...)` à chaque appel `POST /chat` avec succès.
- Les tests (`tests/test_session_store.nim` et `tests/test_http_session_restart.nim`) valident la sérialisation et la non-régression du scrubbing des secrets lors du chargement des sessions.
