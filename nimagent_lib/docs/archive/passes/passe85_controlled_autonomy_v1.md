# Passe 85 — Controlled Autonomy v1 / MissionLoop

## Objectif
L'objectif de cette passe est d'implémenter un moteur d'exécution autonome et borné pour le `MissionPlan`. Ce moteur (la `MissionLoop`) exécute les étapes prévues de manière synchrone en garantissant une application rigoureuse de la politique de sécurité (Zero-Trust) : validation de la fraîcheur du contexte, respect strict des autorisations d'exécution, blocage de la promotion autonome, et fourniture d'une télémétrie complète d'audit.

La directive principale : **L’autonomie v1 ne doit pas donner plus de droits à l'agent ; elle doit seulement éviter que l'utilisateur n'ait à relancer manuellement chaque étape sûre.**

## Architecture de la `MissionLoop`

La `MissionLoop` est conçue comme une boucle fermée et synchrone. Elle s'arrête préemptivement dès qu'elle rencontre une incertitude, un besoin d'approbation ou un risque de sécurité.

### 1. Structure de Boucle et Bornes
- La fonction `runMissionLoop` itère sur les étapes du plan à l'aide de `nextExecutableStep`.
- Le paramètre `config: MissionLoopConfig` définit le comportement d'autonomie avec notamment un nombre maximal d'itérations (`maxSteps`, par défaut 10) pour éviter les boucles infinies ou la surconsommation de jetons.
- Le champ `MissionPlan.audit` est alimenté à chaque étape exécutée, avec des clés comme `missionLoopStepsRun`, `missionLoopStopReason`, garantissant la traçabilité complète des raisons de l'arrêt de la boucle.

### 2. Politique de Sécurité et Zero-Trust
La boucle applique un ensemble de règles inflexibles (la politique `ProjectWorkspacePolicy`) :
- **Fraîcheur des données (`staleContext`)** : À chaque itération, la boucle valide le cache. Si une cible d'une étape implique des fichiers marqués "stale", la boucle s'arrête (raison : `mlsStaleEvidence`).
- **Isolation du RAG (`freshContextRequiredAfterRag`)** : Si le plan a utilisé des indices issus de recherches sémantiques (RAG), l'audit marque `freshContextRequiredAfterRag = true`. La boucle exige alors qu'une vue canonique (`cvRaw`) fraîche existe avant de permettre la création d'un correctif.
- **Blocage de la Promotion (`akPromotePatch`)** : Les étapes dangereuses comme la promotion d'un correctif ou l'exécution de code arbitraire s'arrêtent pour exiger une approbation manuelle, et la boucle s'interrompt avec la raison `mlsNeedsApproval`.

### 3. Gestion des Dépendances
- Les dépendances nécessaires (telles que le workspace, le cache, et les fournisseurs de LLM) sont injectées via le paramètre `AssistantExecutionDeps`.
- La boucle gère les requêtes d'approbation en déléguant au `approval_checkpoint`, garantissant que toute action requérant une autorisation formelle bloque le plan si un jeton n'a pas été préalablement fourni.

## Choix de Design
1. **Pas de processus en arrière-plan (Background Worker)** :
   Afin de maintenir la stabilité et la prévisibilité du comportement agentique, la boucle est entièrement synchrone et explicite. Elle s'inscrit dans un flux d'événements classique déclenché par l'utilisateur ou par le système de gestion.
2. **Pas d'auto-run de commandes arbitraires** :
   Les tests et la compilation en mode Sandbox sont autorisés si la politique le stipule (`allowExec: true`), mais aucune exécution de commandes arbitraires n'est permise de manière inconditionnelle ou non suivie.
3. **Audit continu (`audit`)** :
   L'enregistrement méticuleux dans `plan.audit` remplit les exigences du module de vérification (`agent_architecture_review.md`). Le rapport d'audit documente tous les arrêts motivés par des raisons de sécurité.

## Fichiers Implémentés
- `src/assistant/mission_loop.nim` : La boucle d'exécution synchrone, contenant la logique `runMissionLoop`, les structures de configuration, et les vérifications de la politique.
- `tests/test_mission_loop.nim` : La suite de tests exhaustifs vérifiant la sécurité (tests sur les fichiers stale, l'isolation du RAG, les étapes read-only, etc.).

## Conclusion
Le `MissionLoop` est la première itération formelle vers l'autonomie agentique bornée. Il dote l'assistant de capacités d'enchaînement de tâches fastidieuses (lecture, analyse, préparation) tout en préservant le caractère inattaquable de l'environnement grâce à des vérifications de sécurité préemptives.
