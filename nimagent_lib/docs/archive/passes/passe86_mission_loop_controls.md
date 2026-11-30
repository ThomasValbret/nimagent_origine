# Passe 86 - MissionLoop HTTP/UI Controls

## 1. Objectif
Rendre la `MissionLoop` contrôlable depuis le daemon HTTP et le frontend (Cockpit Local), en implémentant une méthode sécurisée permettant de déclencher un lot fini d'étapes sans recourir pour le moment à un ordonnanceur (scheduler) ni à un travailleur d'arrière-plan (background worker). 

La contrainte principale est la **sécurité zero-trust** côté serveur : le frontend ne peut pas forcer une promotion (`allowPromotion = false`) et le nombre maximum d'étapes est plafonné côté serveur, même si le frontend tente d'en demander plus.

## 2. Implémentation Backend

### `assistant_daemon.nim`
- Ajout de la procédure `runMissionLoopDaemon(daemon: AssistantDaemon, requestedMaxSteps: int): Future[MissionLoopResult]`
- Instanciation d'une configuration `MissionLoopConfig` locale où `allowPromotion` est explicitement forcé à `false` et `allowSandboxTests` est `true`.
- Plafonnement du paramètre `maxSteps` (maximum 15) pour éviter le risque d'une boucle longue ou infinie initiée intentionnellement ou non par le client.
- L'audit `MissionPlan` est mis à jour pour suivre le nombre d'étapes effectivement exécutées, la raison de l'arrêt, et les requêtes spécifiques du loop.

### `assistant_http_server.nim`
- **`POST /mission/loop/run`** : Endpoint synchrone acceptant un JSON `{ "maxSteps": N }`. Il invoque `runMissionLoopDaemon` et bloque la requête HTTP jusqu'à la fin de la boucle (le loop exécute des agents synchrones ou attend ses hooks asyncs localement). Renvoie un résumé d'exécution.
- **`GET /mission/loop/last`** : Expose les résultats du dernier run, enregistrés dans l'état du daemon (`lastMissionLoopResult`), utiles pour réafficher le statut après un rafraichissement de page.

### `mission_loop.nim`
- Utilisation de `mlsStepFailed` ou autres membres de l'enumération `MissionLoopStopReason` pour remonter explicitement la raison de l'interruption au frontend.

## 3. Implémentation Frontend

### `web/index.html` & `web/app.js`
- Création d'un nouveau panneau "Mission Loop Controls" juste en dessous de "Mission Plan".
- Ajout d'un `<input type="number">` pour définir la limite d'étapes voulue (jusqu'à 15).
- Ajout du bouton "Run Safe Steps" (`#btn-run-mission-loop`).
- Intégration de fonctions asynchrones (`fetchMissionLoopLast`) pour interroger `GET /mission/loop/last` et rafraîchir l'interface (affichage des étapes exécutées et de la raison d'arrêt en rouge ou vert selon le succès).
- Le rafraîchissement des états globaux a été corrigé via une consolidation de la méthode globale `reloadAll()`.

## 4. Stratégie de Test

Un fichier `test_http_mission_loop.nim` a été implémenté pour vérifier rigoureusement :
1. Le respect des limites (Capping `maxSteps` à 15 au maximum par le serveur).
2. L'interdiction de promotion (Le endpoint HTTP ignore `allowPromotion = true` si injecté, et ne procède jamais à une promotion de code).
3. La restitution de la summary via `GET /mission/loop/last` et la trace de l'audit dans `mission_plan`.

Les tests ont validé que le client HTTP asynchrone peut déclencher l'action et que le serveur applique bien ses mesures d'atténuation (Zero Trust).
