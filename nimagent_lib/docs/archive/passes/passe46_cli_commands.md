# Passe 46 : Assistant CLI Commands

La Passe 46 vient se greffer par-dessus le `AssistantDaemon` (créé lors de la Passe 44) pour fournir un outillage de contrôle interactif à l'utilisateur lors d'une boucle REPL (`stdin/stdout`), sans pour autant lui donner des privilèges excessifs sur le runtime.

## Objectif

L'objectif est d'offrir des commandes commençant par une barre oblique (`/`) permettant d'inspecter l'état interne de l'assistant, de l'auditer ou de réinitialiser la session, tout en respectant strictement les règles de sécurité établies par le backend d'intelligence. 

**Ces commandes sont des lecteurs de l'état, elles ne by-passent aucune sécurité du système.**

## Commandes implémentées (`src/assistant/assistant_cli_commands.nim`)

1. **`/help`**
   - Affiche la liste des commandes disponibles.
   
2. **`/memory`**
   - Interroge le `PersonalMemoryStore` pour afficher un résumé des souvenirs.
   - **Contrainte de sécurité** : Les souvenirs qualifiés de `mckSecret` ou `mckSensitive` sont ignorés lors du dump afin de ne pas divulguer d'informations critiques à l'écran. Ce n'est pas un dump JSON brut de la DB.

3. **`/history`**
   - Affiche le contenu actuel du `ConversationHistory`.
   - **Contrainte de sécurité** : L'historique respecte les *redactions* (masquage) appliquées par la `MemoryWriteGate` (par exemple, si l'utilisateur a tenté de stocker un mot de passe au tour précédent, l'historique affiche `[REDACTED - Secret Refusé]`).

4. **`/workspace`**
   - Affiche le `workspaceSummary` du dernier tour (`turn`).
   - Idéal pour voir quelles sources ont été lues et quels sous-agents ont été appelés sans parcourir manuellement la structure en mémoire.

5. **`/audit`**
   - Extrait les métriques d'exécution du dernier tour (Mode activé, décision de la Gate de mémoire, statut du Commit mémoire).

6. **`/clear`**
   - Efface le `ConversationHistory` (la mémoire de travail de la session REPL).
   - **Important** : N'efface *pas* le `PersonalMemoryStore`. La mémoire de long terme de l'assistant reste intacte.

7. **`/exit` ou `/quit`**
   - Met un terme proprement à la boucle REPL.

## Intégration et Extensibilité

- Le gestionnaire de commandes `handleCliCommand` prend le contrôle du prompt avant qu'il ne soit envoyé au `AssistantAsyncRunner`. Si une commande commence par `/`, elle est capturée et exécutée.
- Cette architecture "Middleware CLI" maintient la pureté de la couche de l'assistant (qui ne gère que les tâches LLM et la mémoire) tout en facilitant l'expérience d'utilisation locale.
- **Règle absolue :** Aucune de ces commandes ne permet de déclencher une action de modification sur le disque hôte (Patch) ou d'outrepasser l'ActorGate. L'interface CLI de contrôle est limitée à un rôle d'observabilité.
