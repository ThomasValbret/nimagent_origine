# Cartographie des Modules (MODULE_MAP)

Ce document fournit la cartographie officielle de l'architecture du SDK NimAgent, répertoriant les rôles, les responsabilités et les dépendances de chaque module.

---

## Organisation Globale des Sources

```mermaid
graph TD
  A[src/nimagent.nim] --> B[src/agent.nim]
  A --> C[src/providers/]
  A --> D[src/memory/]
  A --> E[src/assistant/]
  A --> F[src/contextual_safety_runtime/]
  
  E --> F
  E --> D
  E --> C
  F --> C
```

---

## 1. Couche Assistant (`src/assistant/`)
Cette couche orchestre le cycle de vie de haut niveau de l'assistant autonome et ses interactions avec le workspace utilisateur.

| Module | Rôle principal | Dépendances directes |
|--------|----------------|----------------------|
| `project_workspace.nim` | Modélise l'espace de travail utilisateur (découverte, scan initial, ignores). | `project_workspace_policy.nim` |
| `project_workspace_policy.nim` | Définit les règles et limitations d'accès (chemins autorisés/exclus). | Standard library uniquement |
| `project_rag_index.nim` | Indexation RAG heuristique des 10 premières lignes des fichiers du workspace. | `project_workspace.nim` |
| `project_architecture_report.nim` | Analyse de la structure du workspace et rédaction d'un rapport markdown. | `project_workspace.nim`, `assistant_mode_executor.nim` |
| `mission_plan.nim` | Représentation d'une séquence stratégique d'étapes (Plan de Mission). | Standard library uniquement |
| `mission_plan_executor.nim` | Exécuteur pas-à-pas de la mission avec gestion des pauses de sécurité. | `mission_plan.nim`, `approval_checkpoint.nim` |
| `approval_checkpoint.nim` | Gestion des checkpoints d'approbation humaine et des jetons d'autorisation. | `mission_plan.nim` |
| `background_jobs.nim` | Définition des structures de tâches asynchrones en arrière-plan. | Standard library uniquement |
| `background_job_store.nim` | Magasin en mémoire pour la file d'attente et l'isolation des tâches. | `background_jobs.nim` |
| `background_job_executor.nim` | Moteur d'exécution des tâches en arrière-plan. | `background_job_store.nim`, `assistant_daemon.nim` |

---

## 2. Couche Contextuelle de Sécurité (`src/contextual_safety_runtime/`)
Cette couche fournit les mécanismes de sandbox, de validation de correctifs et de promotion sécurisée.

| Répertoire / Module | Rôle principal | Dépendances directes |
|---------------------|----------------|----------------------|
| `patch/patch_types.nim` | Modélise les hunks, les propositions de patch et les rapports de promotion. | `core/context_types.nim` |
| `patch/patch_sandbox.nim` | Gestion de l'isolation physique du code (copie/suppression sous `/tmp`). | `src/core/security.nim` |
| `patch/sandbox_patch_apply.nim` | Application unitaire des hunks dans le répertoire isolé. | `patch_types.nim`, `patch_sandbox.nim` |
| `patch/promotion_plan.nim` | Calcul des deltas et comparaison d'intégrité avant la fusion définitive. | `patch_types.nim`, `core/context_types.nim` |
| `core/context_types.nim` | Types de base (provenances, sources, vues, hashes). | `src/assistant/project_workspace_policy.nim` |

---

## 3. Couche Mémoire (`src/memory/`)
Gère l'apprentissage autonome et l'isolation de la mémoire.

| Module | Rôle principal | Dépendances directes |
|--------|----------------|----------------------|
| `personal_memory_store.nim` | Persistance locale au format JSON des faits et préférences. | `memory_candidate.nim` |
| `memory_candidate.nim` | Définitions typées des faits candidats et scopes. | Standard library uniquement |
| `memory_write_gate.nim` | Contrôle d'écriture bloquant les secrets. | `memory_candidate.nim` |

---

## 4. Couche Providers (`src/providers/`)
Abstraction uniforme pour l'inférence.

| Module | Rôle principal | Dépendances directes |
|--------|----------------|----------------------|
| `base.nim` | Définition de la classe racine `LLMProvider` et des méthodes asynchrones. | `src/messages.nim` |
| `lmstudio.nim` | Implémentation compatible OpenAI pour serveur LMStudio. | `base.nim` |
| `model_capability_profile.nim` | Définition des profils de capacités et validation des modes autorisés. | Standard library uniquement |
| `model_capability_registry.nim` | Registre global associant les modèles à leurs profils respectifs. | `model_capability_profile.nim` |
