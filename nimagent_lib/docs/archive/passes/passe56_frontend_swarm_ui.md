# Passe 56 - Frontend Sessions & Swarm UI Polish

## Objectif
Le frontend local doit afficher proprement les sessions actives et les résultats d'exécution Swarm (les sous-agents) sans ajouter aucun nouveau pouvoir d'orchestration ou de contrôle à l'interface utilisateur.

## Principes de Sécurité

**Le frontend n’est pas une interface d’orchestration Swarm.**
Il est exclusivement une interface d’observabilité. 

* Les profils Swarm sont sélectionnés et bornés côté backend (Passe 54, Passe 55).
* Le frontend lit l'audit et le workspace via `GET /audit/last` et `GET /workspace/last` pour afficher les droits effectifs accordés au sous-agent.
* Le frontend n'a et ne doit avoir **aucune route** pour déclencher manuellement un sous-agent (`/subagent/spawn`), autoriser une modification mémoire globale (`/memory/write`), demander un patch (`/patch`) ou promouvoir un patch (`/promote`).
* Le frontend affiche les limites de manière transparente :
  * Profil sélectionné
  * Mode lecture seule (readOnly)
  * Capacités de patch, de promotion et d'écriture mémoire (toutes désactivées par défaut pour les sous-agents d'analyse).

## Implémentation

* `web/index.html` : Ajout d'un `#swarm-panel` dans la colonne de droite pour héberger l'observabilité du sous-agent.
* `web/app.js` :
  * Extraction de `fullAudit` depuis la route `/audit/last`.
  * Analyse du texte d'audit pour extraire `SubagentProfile`, `SubagentReadOnly`, etc.
  * Extraction du bloc `[wikSubAgentResult]` depuis le workspace via `GET /workspace/last`.
* `src/assistant/conversation_history.nim` : Ajout du champ `fullAudit` au `ConversationTurn` pour qu'il survive au rechargement de session et soit exposé par `/audit/last`.
* `tests/test_front_swarm_ui_static.nim` : Tests de non-régression s'assurant qu'aucune des routes dangereuses n'a été ajoutée accidentellement dans `app.js` ou dans le HTML.
