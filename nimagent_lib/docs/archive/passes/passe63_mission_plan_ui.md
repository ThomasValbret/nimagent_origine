# Passe 63 - MissionPlan UI / Plan Observability

## Objectif
La Passe 63 vise à exposer l'état et l'avancement du plan stratégique (MissionPlan) dans l'interface utilisateur web locale, sans pour autant fournir (pour le moment) les contrôles d'interaction directe (comme exécuter, valider, ou promouvoir). L'objectif est strictement de l'ordre de l'observabilité ("read-only"), permettant à l'utilisateur de comprendre la stratégie adoptée par l'assistant avant de lui confier de nouvelles instructions.

## API & Backend
- **Endpoint `GET /plan/last`** : Ce nouveau route HTTP renvoie de manière sécurisée (expurgée du prompt brut) le dernier plan de mission généré pour le tour de la session active.
- **Rendu JSON (`mission_plan_render.nim`)** : Une logique spécialisée convertit le plan interne en JSON minimaliste, recensant les étapes complétées, bloquées, et celles requérant une approbation. Le format est standardisé pour simplifier l'intégration Frontend.
- **Persistance en Session (`AssistantDaemon`)** : La référence au dernier `MissionPlan` généré est désormais attachée à l'état en mémoire du démon (dans `AssistantDaemon`), ce qui rend son accès O(1) pour l'API HTTP sans nécessiter de recompilation complète de l'historique asynchrone.

## Frontend (Cockpit)
- **Panneau Mission Plan** : Un nouveau conteneur dédié à l'affichage des étapes est intégré entre le fil de chat et l'audit.
- **Synchronisation dynamique (`app.js`)** : Lors d'un retour d'un échange (endpoint `/chat`) ou lors d'un basculement de session, l'application interroge `/plan/last` et rafraîchit visuellement les étapes sous forme de case à cocher textuelles `[✓]`, `[x]`, `[!]`, ou `[ ]`.
- **Détails additionnels** : Les risques soulevés (`risks`), les avertissements (`warnings`), et les informations manquantes identifiées par le planificateur s'affichent sous les étapes pour alerter l'opérateur.

## Sécurité & Contraintes respectées
- Aucun bouton `executeStep` ou `approve` n'est implémenté. L'utilisateur ne peut pas court-circuiter ou altérer le flux par le Frontend. L'objectif est purement informatif.
- L'API gère la réponse `missionPlanCreated: false` si l'utilisateur a envoyé une commande basique (ex. "Bonjour") ne requérant pas de planification complexe.

## Tests implémentés
- `test_mission_plan_render.nim` : Vérifie le formatage structuré JSON, le décompte des requêtes d'approbation et l'absence de fuite des prompts/données brutes.
- `test_http_mission_plan.nim` : Démarre le serveur local et exécute un cycle de planification asynchrone complet par HTTP POST/GET pour certifier l'exposition cohérente du plan après exécution de correctifs de bug.
- `test_front_mission_plan_static.nim` : Analyse formellement `index.html` et `app.js` pour s'assurer que les boutons dangereux (execute, promote, approve) ne sont pas injectés, même commentés, conformément à la consigne de blocage strict pour cette itération.
