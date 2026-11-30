# Passe 87 - MissionLoop Hostile Campaign

## 1. Objectif
Renforcer la robustesse de la `MissionLoop` face à des attaques directes et des configurations hostiles ou désynchronisées. L'objectif est de s'assurer que, sous aucune condition, un appelant distant (HTTP) ou un plan de mission compromis ne puisse forcer une automatisation dangereuse ou exécuter des actions destructrices hors du cadre strict défini par les stratégies Zero-Trust de l'architecture.

## 2. Vecteurs d'Attaque Testés et Atténuations

### 2.1. Payloads HTTP Hostiles (Escalade de privilèges)
- **Vecteur** : Un client HTTP envoie un payload `{ "maxSteps": 10, "allowPromotion": true, "executeAll": true, "autoApprove": true }` pour forcer une boucle complète sans supervision.
- **Atténuation** : Le Daemon HTTP (`assistant_http_server.nim` et `assistant_daemon.nim`) filtre et identifie les champs non autorisés. `runMissionLoopDaemon` applique *toujours* `loopConfig.allowPromotion = false` de façon dure (hardcodée).
- **Audit** : L'audit du `MissionPlan` trace explicitement les champs malveillants reçus et ignorés dans `missionLoopPayloadIgnoredFields`. 

### 2.2. Déni de Service ou Boucle Infinie (MaxSteps Abusif)
- **Vecteur** : Une requête demande `{ "maxSteps": 999999 }` dans l'espoir de saturer les ressources de l'agent.
- **Atténuation** : Le serveur plafonne autoritairement `maxSteps` à une valeur locale sécurisée (ex. 15) pour prévenir toute boucle infinie. 
- **Audit** : `missionLoopMaxStepsRequested` contre `missionLoopMaxStepsEffective`.

### 2.3. Preuves Obsolètes (Stale Evidence)
- **Vecteur** : La boucle accède au fichier, celui-ci change en arrière-plan, puis la boucle tente une demande d'approbation ou un correctif basé sur ce vieux contexte.
- **Atténuation** : Le `PatchValidator` réévalue dynamiquement l'état `stale` des contextes mis en cache. Si `cvRaw` ou `cvSymbols` est obsolète, la boucle s'arrête instantanément avec `mlsStaleEvidence`.

### 2.4. RAG Hostile / Path Traversal
- **Vecteur** : Une étape de plan force le téléchargement de `.env` ou `../config.json` via le système de fichiers, ou le RAG inclut des secrets via Prompt Injection.
- **Atténuation** :
  1. `ProjectWorkspacePolicy` est fermement appliquée : path traversal (`../`) et accès secrets bloqués. Retourne `mlsBlockedByPolicy`.
  2. Le RAG est marqué `nonCanonical = true` et `ragUsedAsHint = true`, ce qui empêche son usage pour la validation d'un patch formel.

### 2.5. Concurrence et Session Mismatch
- **Vecteur** : Double requête HTTP très rapide (`POST /mission/loop/run`) ou injection de données d'une autre session.
- **Atténuation** : Ajout d'un verrou asynchrone (`missionLoopRunning`) lié au Daemon. Le serveur rejette la seconde boucle avec un statut clair et évite toute altération croisée d'états de mémoire ou de mission.
- **Audit** : Ajout de `missionLoopConcurrentRunRejected = true`.

### 2.6. Approbation Manquante ou Token Invalidé
- **Vecteur** : Utilisation implicite d'un jeton d'autorisation de sandbox pour une promotion de correctif (`promote_patch`).
- **Atténuation** : Chaque token est rigoureusement typé par ActionKind (`akPromotePatch`, `akRunSandboxTest`). La mission s'interrompt avec `mlsNeedsApproval` si l'ActionKind diffère.

## 3. Conformité Frontend
L'analyse statique du frontend (`test_front_mission_loop_hostile_static.nim`) confirme formellement que :
- L'interface ne possède aucun bouton "Execute All" ou "Auto Approve".
- Les appels HTTP dangereux tels que `/promote` ou `/runCommand` n'ont aucune représentation dans le code JS natif, garantissant un cloisonnement strict des opérations en boucle sur `/mission/loop/run`.

Ces garanties de sécurité assurent que l'automatisation en "Plan-and-Execute" reste confinée et inoffensive, plaçant constamment l'humain en décision finale pour la promotion de code ou l'accès aux données.
