# Passe 101 — Background Jobs Hostile Campaign

## Concept

Cette passe étend la **Passe 100** en menant une campagne de durcissement (hostile campaign) contre l'infrastructure des Background Jobs nouvellement créée.
Avant de développer les véritables `executors` pour ces jobs (RAG, Rapport, Rescan), il est impératif de garantir que le système ne pourra **jamais** être détourné pour contourner le modèle de sécurité de l'agent.

## Vecteurs d'Attaque Testés et Atténués

1. **Payload d'Escalade (Injection HTTP)**
   - *Attaque* : Envoyer un JSON avec `"runCommand": "rm -rf ."`, `"allowPromotion": true`, `"patch": "..."`.
   - *Défense* : Le `BackgroundJobStore` via `validateBackgroundJobRequest` filtre explicitement et ignore ces champs dangereux. Ces tentatives sont enregistrées dans le log d'audit sous `ignoredPayloadFields`.

2. **Types de Jobs Inexistants ou Malicieux**
   - *Attaque* : Tenter de créer un job de type `"bjkPromotePatch"`.
   - *Défense* : L'enumération `BackgroundJobKind` ne contient statiquement aucune définition d'action mutante ou destructrice. Les requêtes illégales renvoient une erreur HTTP 400 immédiate.

3. **Fuite Cross-Session (Session Isolation)**
   - *Attaque* : La session B tente de lire ou annuler (cancel) un job appartenant à la session A.
   - *Défense* : Le serveur HTTP exige la correspondance entre le `sessionId` du demandeur et le `sessionId` du propriétaire du job. En cas d'inadéquation, l'API répond par un `HTTP 403 Forbidden`.

4. **Flood Local (Déni de Service en Mémoire)**
   - *Attaque* : Un client malveillant lance 10 000 requêtes de création de jobs pour provoquer un OOM (Out of Memory).
   - *Défense* : Une limite stricte (`maxQueuedJobsPerSession = 50`) est imposée lors de la création d'un job. Dépasser ce seuil lève une erreur (HTTP 429).

5. **Front Hostile (Analyse Statique)**
   - *Attaque* : Un développeur ou attaquant réintroduit par inadvertance un bouton d'exécution libre en arrière-plan.
   - *Défense* : Une série de tests statiques parse l'interface utilisateur pour interdire l'apparition de termes tels que "autoRun", "runForever", "promotePatch", garantissant le respect du "Controlled UX".

## Nouveaux Champs de Traçabilité

Afin d'assurer la visibilité de ces restrictions, l'objet `BackgroundJob` a été enrichi avec les propriétés de traçabilité suivantes :
- `ignoredPayloadFields`
- `policyDecision`
- `projectBoundaryChecked`
- `readOnly` (Toujours `true`)
- `promotionAttempted` (Toujours `false`)
- `approvalCreated` (Toujours `false`)
- `runCommandAttempted` (Toujours `false`)

## Invariants Stricts

**La Passe 101 maintient la ligne dure :**
- Un job ne contient aucune boucle de retry automatique.
- Un job n'a pas accès au filesystem en dehors de la `ProjectWorkspacePolicy`.
- Un job n'est pas périodique (pas de cron).
- Aucune donnée persistante complexe n'a été ajoutée, garantissant que les jobs ne puissent pas outrepasser la durée de vie locale de la session ou du daemon.
