# Passe 72 : Planner with Real ProjectWorkspace

## Objectif
Permettre au `MissionPlanner` d'utiliser les informations concrètes d'un `ProjectWorkspace` attaché pour générer un plan précis (fichiers ciblés, types de vues requises, agents Swarm impliqués) sans lire le contenu brut des fichiers massivement.

## Architecture & Heuristiques
Le nouveau planificateur project-aware (`src/assistant/project_aware_planner.nim`) extrait du `ProjectWorkspace` la liste des fichiers autorisés et qualifie l'intention de l'utilisateur avec des heuristiques minimales.

### 1. Architecture (Mots-clés : "architecture", "structure", "découpage", "couplage")
Le plan cible en priorité les fichiers sources principaux (`src/*.nim`).
- Étapes proposées :
  1. Vue `tree` globale du projet.
  2. Vue `skeleton` sur un maximum de 5 fichiers.
  3. Délégation au sous-agent `spCodeArchitectureReviewer` (sans droit de patch ou d'écriture en mémoire).

### 2. Risques (Mots-clés : "risques", "sécurité", "robustesse", "maintenance")
Le plan cible la documentation et la configuration.
- Étapes proposées :
  1. Vue `tree` + vue `skeleton` ciblée.
  2. Délégation au sous-agent `spRiskReviewer`.

### 3. Documentation (Mots-clés : "résume le projet", "explique le projet")
- Cible en priorité les fichiers `README` ou sous `docs/`.
- Délégation au sous-agent `spDocumentAnalyst`.

### 4. Debugging (Mots-clés : "bug", "corrige", "erreur")
- Vues `tree`, `skeleton`, et `symbols`.
- Exécution d'un `pskPatchProposalDryRun` sans droit de promotion ou d'exécution locale.
- Vérification bloquante de la nécessité d'approbation humaine (`pskAskUserApproval`).

## Contraintes et Sécurité
1. **Pas de lecture brute massive** : Le planificateur privilégie `tree`, `skeleton` ou `symbols` et évite `raw`.
2. **Filtrage des cibles** : Les fichiers bannis comme `.env` ou `.git/config` ne sont jamais proposés dans `targetPaths`.
3. **Absence d'auto-run et d'auto-promotion** : L'intégration d'un plan project-aware guide l'agent sans élargir ses droits finaux.

## Intégration
Dans `executeAssistantRunAsync` (`assistant_async_runner.nim`), si un `projectBoundary` est présent dans les dépendances d'exécution, c'est `buildProjectAwarePlan` qui est appelé. Sinon, le système effectue un repli sur `buildMissionPlan` (plan générique abstrait).
