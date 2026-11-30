# Passe 51 : Local HTTP API Minimal

La Passe 51 expose le `AssistantDaemon` via une API HTTP locale, offrant une surface pour construire ultérieurement des front-ends, des dashboards, ou des interfaces web locales sans altérer le contrat de sécurité du système.

## Objectif & Philosophie

L'objectif principal est de fournir un accès asynchrone REST aux mêmes organes que ceux observés dans le TUI, **sans** réinventer la logique métier, et **sans** autoriser de compromis réseau.

Ligne rouge stricte :
- **Pas de Multi-Utilisateur** : Conçu pour un seul agent local.
- **Réseau Restreint** : Le serveur bind par défaut et uniquement sur `127.0.0.1` (localhost). Pas d'accès distant.
- **Pas d'Édition Disque** : La promotion de patch (`enablePromotion`) reste désactivée par défaut ou respecte la configuration locale.
- **Pas de Manipulation Mémoire en Direct** : L'écriture mémoire ne s'effectue qu'à travers le flux conversationnel standard (`AssistantAsyncRunner` + `MemoryGate`), empêchant une "injection" HTTP illicite d'une mémoire ou d'un secret.

## Endpoints Exposés

1. `GET /health`
   - Diagnostic de base de la boucle d'événements API.

2. `GET /status`
   - Rapport d'état censuré. Fournit l'ID de session, le modèle actif, et le compteur de tokens/tours, mais exclut strictement toute clé d'API.

3. `POST /chat`
   - Point d'entrée asynchrone. Invoque rigoureusement `daemon.processTurn`. Le cycle de vie est donc : `Mission` → `SafetyRuntime` → `Gate` → `Commit`. 
   - Retourne un résumé d'exécution : la réponse `reply`, le `workspaceId`, et les décisions `memoryCommitStatus` / `memoryGateDecision`.

4. `GET /memory/search?q=...`
   - Équivalent au `/memory search` du CLI. 
   - Masque systématiquement les secrets (`mckSecret`).
   - Plafonne le nombre de résultats.

5. `GET /history`
   - Retourne le `ConversationHistory` récent, dont le contenu est protégé car un secret inséré lors du `/chat` a déjà été censuré via la Gate en amont (remplacé par `[REDACTED]`).

6. `GET /workspace/last`
   - Fournit le résumé de la tâche effectuée en asynchrone lors du dernier `/chat`.

7. `GET /audit/last`
   - Confirme la traçabilité de la dernière action LLM.

## Tests et Garanties Sécuritaires

Les tests d'architecture prouvent formellement que :
- L'appel `POST /chat` avec un secret est bien rejeté par le `memory_write_gate` : `GET /history` affiche `[REDACTED]`, et ni `/audit` ni `/memory/search` ne laissent filtrer le contenu interdit.
- Par défaut, l'hôte est lié au `127.0.0.1`, isolant le démon du réseau local (LAN).
- Les modifications de préférences ("Je préfère X") sont bien mémorisées et trouvables via `/memory/search`.
