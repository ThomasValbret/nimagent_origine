# Passe 64 - Human Approval Checkpoints

## Objectif
Le but de la Passe 64 est d'introduire un mécanisme d'approbation humaine, structuré sous forme de jetons (`ApprovalToken`) consommables, afin de bloquer l'exécution d'actions sensibles (comme la promotion d'un correctif de code) tant que l'utilisateur n'a pas explicitement donné son accord via l'interface locale.

## Modèle de Données (`approval_checkpoint.nim`)
Nous avons introduit plusieurs types dédiés :
- **`ApprovalKind`** : Représente la nature de l'action (`akPromotePatch`, `akRunSandboxTest`, etc.).
- **`ApprovalRequest`** : La demande générée par le système pour l'utilisateur, contenant l'action demandée et le motif, et conservée en état `apsPending`.
- **`ApprovalToken`** : Le jeton à usage unique délivré si la requête est approuvée. Il est rattaché à une action spécifique, une étape de plan précise, et expire au bout d'un certain temps.

## Flux de Processus
1. **Génération (`AssistantAsyncRunner`)** :
   Lorsqu'une action est bloquée par l'heuristique (ex. un correctif est prêt mais n'est pas encore promu), l'exécuteur génère une `ApprovalRequest` qui est remontée dans `AssistantRunResult`.
2. **Collecte (`AssistantDaemon`)** :
   Le démon de l'assistant mémorise la requête en tant que `pendingApprovals`.
3. **Approbation (`AssistantHttpServer`)** :
   Le frontend appelle `POST /approval/:id/approve`. Le système vérifie la validité de la requête et délivre un `ApprovalToken` qui est stocké dans les `activeTokens` de la session.
4. **Consommation (`AssistantAsyncRunner`)** :
   Au tour de discussion suivant, les `activeTokens` sont passés via les `AssistantExecutionDeps`. Lors de la tentative d'action, le runner vérifie s'il existe un jeton valide, autorise l'action, et renvoie l'ID du jeton consommé pour clôturer la requête côté démon (`apsConsumed`).

## Règles et Sécurité
- Le jeton d'approbation ne contourne *jamais* le bac à sable ou le système de révision du `ContextualSafetyRuntime`. Il agit comme un drapeau externe d'autorisation (`allowPromotion`) pour des étapes préalablement préparées et validées mécaniquement.
- Les requêtes et les jetons sont isolés et ont une durée de vie (expirables).
- L'API frontend s'assure qu'aucun bouton "Action directe" (qui ignorerait l'approbation) n'est exposé. La communication se fait exclusivement par le système d'approbation.
