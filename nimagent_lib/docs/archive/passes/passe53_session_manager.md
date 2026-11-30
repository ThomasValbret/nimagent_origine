# Passe 53 : Local Session Manager

La Passe 53 introduit une gestion de **sessions parallèles** au sein de l'API HTTP locale de NimAgent, permettant à l'utilisateur de mener plusieurs discussions de front sans croisement de contexte, tout en partageant sa mémoire personnelle globale.

## Objectif & Philosophie

Le problème que résout la Passe 53 est l'isolation du *Contexte Court* sans isoler le *Contexte Long*. 
Si l'utilisateur travaille sur le projet A puis souhaite poser une question rapide sur le projet B, la mémoire conversationnelle (`ConversationHistory`) et le contexte immédiat (`MissionWorkspace`) ne doivent pas s'entrelacer, sous peine de polluer le LLM.

Cependant, il ne s'agit pas de vrai multi-utilisateur :
- La mémoire personnelle (`PersonalMemoryStore`), qui contient des préférences globales (ex: "J'aime les réponses brèves"), est partagée entre toutes les sessions.
- L'API reste confinée à `127.0.0.1`.
- Il n'y a ni authentification (`login`), ni permissions, ni JWT, ni cookies sécurisés. Le `sessionId` est un simple UUID de routage local, pas un jeton cryptographique d'autorisation.

## Architecture

Le `AssistantSessionManager` sert de chef d'orchestre pour plusieurs instances de `AssistantDaemon`. 

1. **Ressources Isolées (Par Daemon/Session)** :
   - `ConversationHistory` (Historique des échanges courts).
   - `MissionWorkspace` (État asynchrone des analyses en cours).
   - `TurnCount` et `Audit` (Traçabilité des décisions du tour).

2. **Ressources Partagées (Globale au Manager)** :
   - `AssistantExecutionDeps` (Le pool des providers LLM).
   - `AssistantLocalConfig` (Le modèle courant, l'autorisation de promotion).
   - `PersonalMemoryStore` (La mémoire à long terme stockée sur disque).

## Nouveaux Endpoints

- `POST /session/new` : Instancie un nouveau `AssistantDaemon` vierge mais relié aux ressources globales. Retourne le `sessionId`.
- `GET /session/list` : Retourne la liste des sessions disponibles.
- `POST /session/select` : Change la session active pour les prochains appels de `/chat` ou `/history`.
- L'UI (le front-end local) met à jour son état asynchrone lors du basculement d'une session à l'autre via un simple `<select>`.

## Garanties Testées (`test_assistant_session_manager.nim`)

- L'historique d'une "Session A" est totalement étanche vis-à-vis d'une "Session B".
- Le résumé du *Workspace* d'une session est invisible depuis l'autre.
- Les mémoires apprises (ex: `mckPreference`) dans une session remontent dans les recherches de l'autre session, confirmant le contrat "Contexte court isolé, Contexte long partagé".
