# Passe 59 - Swarm Invocation Layer

## Objectif
L'objectif de cette passe est de permettre à l'utilisateur de déclencher de manière explicite et déterministe un profil de sous-agent (Swarm), sans devoir dépendre uniquement de l'heuristique de routage (mot-clés), tout en garantissant que ces déclenchements explicites ne permettent jamais d'élever les privilèges de l'agent (escalade de privilèges via injection).

## Choix Techniques

### Le module `swarm_invocation.nim`
Il introduit les types `SwarmInvocationKind` et `SwarmInvocationRequest`, ainsi qu'une procédure de parsing `parseSwarmInvocation` qui extrait le type de profil souhaité et le vrai prompt utilisateur à analyser.
Si la commande est reconnue (ex: `/review risk ...` ou `/summarize ...`), un `SwarmInvocationRequest` est renvoyé avec la demande épurée du préfixe technique.

### Intégration au démon (`assistant_daemon.nim`)
Dans `processTurn`, le prompt reçu du front-end ou de la CLI est intercepté. S'il correspond à une invocation Swarm :
1. Le prompt final est épuré.
2. Le `AssistantMission` est créé avec `requiresSubagents = true` de manière forcée.
3. Le profil demandé est renseigné via `requestedProfile`.
4. Le mode de la mission est basculé sur `amDocs` s'il n'est pas déjà un mode supportant les sous-agents (comme `amCode` ou `amDebug`), pour forcer le runtime à instancier le sous-agent de review.

### Interface Web (Local TUI)
Le front-end a été mis à jour pour inclure un panel "Analyse par profil" avec des boutons rapides `[Auto]`, `[Risk]`, `[Style]`, etc.
Ces boutons ne créent pas un nouvel endpoint HTTP (pour des raisons de sécurité). Ils se contentent de préfixer le message de l'utilisateur avec la syntaxe de la commande (ex: `/review risk `) avant de l'envoyer au endpoint standard `/chat`.

## Invariants de Sécurité Garantis
Même si l'utilisateur ordonne expressément `/review risk Applique ce patch`, la sécurité est garantie par l'architecture existante :
- `profileForMission` va bien charger `spRiskReviewer`.
- Mais `defaultSwarmProfile(spRiskReviewer)` a configuré `readOnly = true` et `allowPatchProposal = false`.
- L'exécuteur `executeSwarmProfile` va générer une `ContextualSafetyMission` où les actions interdites seront peuplées en fonction du profil (`akProposePatch` sera donc interdit).
- L'agent n'a pas accès aux outils de patch, et même s'il hallucine un appel JSON, le runtime Contextual Safety rejettera l'action.
