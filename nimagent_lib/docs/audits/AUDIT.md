# Audit du SDK nimagent

> Date : 2026-05-13  
> Portée : `src/` (Nim SDK agents IA)  
> Statut : revue sans modification du code

---

## 1. Résumé exécutif

Le SDK nimagent est un projet ambitieux et bien modularisé pour créer des agents LLM compilés en Nim. Il couvre : providers multi-modèles, mémoire hiérarchique (M6), outils avec macro `llmTool`, orchestration d’essaim, harnais cognitif (M1-M7) et couche de sécurité.

**Points forts** : architecture modulaire, hooks ReAct riches, documentation pédagogique épaisse (`GUIDE_FR.md`, `MANUEL_NIMAGENT.md`), compatibilité asynchrone native.

**Risques majeurs** : duplication massive (`src_svg/`), stubs sécuritaires dangereux (`quantum_crypto.nim`), absence de manifeste Nimble, manque de tests, blacklists de sécurité fragiles.

---

## 2. Architecture

### 2.1 Modularité (✅ bon)

- `nimagent.nim` agit comme façade publique unique.
- `agent.nim` centralise le cycle ReAct avec 6 hooks.
- `core/types.nim` et `core/engine.nim` sont des *shims* de compatibilité : bonne pratique pour transitions.
- Séparation claire : `providers/`, `memory/`, `tools/`, `swarm/`, `harness/`, `cognitive/`, `runtime/`.

### 2.2 Duplication critique (❌)

- Répertoire `src_svg/` est une copie quasi-intégrale de `src/` (mêmes fichiers, mêmes noms). Risque de divergence, confusion pour les contributeurs, double maintenance. **Recommandation** : archiver dans une branche git ou supprimer.
- `.ipynb_checkpoints/` présent dans `src/` et `src_svg/` : doit être ignoré par `.gitignore` global.

---

## 3. Qualité du code Nim

### 3.1 Asynchronisme & macros (✅)

- Usage cohérent de `Future[T]` et `async/await`.
- Macro `llmTool` dans `tools/registry.nim` génère automatiquement le JSON Schema à partir de la signature Nim. Très puissant mais complexe ; risque de bugs de macro si les types évoluent.

### 3.2 Gestion des erreurs (🟡)

- Module `runtime/errors.nim` centralise `AppError` avec `wrapException`. C’est bien.
- Mais beaucoup de `discard` sur les appels async critiques (ex: `harness/integration.nim` discard sur `encodeEpisode`).

### 3.3 Performances (🟡)

- `countTokens` fallback fait `text.len div 4` : très approximatif pour la compaction de contexte.
- `harness/orchestrator.nim` pré-alloue des buffers (`array[64,char]`, `seq[float]`) : intention bonne, mais la logique ML reste heuristique.

---

## 4. Sécurité

### 4.1 Validation des actions (🟡)

- `core/security.nim` :
  - `isDangerousAction` utilise des sous-chaînes (`click`, `write`, `exec`) : facilement contournable (`cl1ck`, `wr1te`).
  - `validateParameters` ne gère pas les encodages URL doubles ou les chemins canonisés (`/etc/../etc/passwd`).
  - `containsPathTraversal` détecte `../` mais pas les variants encodés (`%2e%2e` est mentionné mais pas parsé).

### 4.2 Profils à risque (❌)

- `agent_profiles.nim` : `profileComputerVision` force `forceJson = true` et **ne charge pas le harnais** pour économiser le contexte. L’agent a alors des outils OS (clavier, souris, screenshot) sans supervision cognitive. C’est volontaire mais doit être signalé très explicitement.

### 4.3 Cryptographie (❌)

- `security/quantum_crypto.nim` est un **stub dangereux** :
  - Génération de clés par `rand(256)` (PRNG non cryptographique).
  - Aucune implémentation réelle de ML-KEM / ML-DSA.
  - Commentaires `TODO` et `En production` partout.
  - **Risque** : un utilisateur pourrait croire que la communication est post-quantique. Il faut un avertissement en capitales.

### 4.4 Configuration (🟡)

- `config.nim` lit les clés API depuis les variables d’environnement uniquement. C’est acceptable, mais il n’y a pas de chiffrement ou de vault.
- `Eve.nim` contient des chemins absolus (`/home/quentin/Library/Skills`) et un modèle hardcodé (`crow-9b-heretic-4.6`). C’est un exemple, mais ne devrait pas être dans le SDK sans documentation.

---

## 5. Complétude des modules

| Module | Fichier clé | Statut | Commentaire |
|--------|-------------|--------|-------------|
| Providers | `providers/openai_compatible.nim` | Stable | Génération JSON manuelle, pas de retry/timeout visible |
| Memory (basic) | `memory/basic_memory.nim` | Stable | Persistance JSON, sliding window |
| Memory (vector) | `memory/vector.nim` | Alpha | InMemoryStore uniquement, pas de Chroma/Qdrant |
| Tools | `tools/registry.nim` | Stable | Macro `llmTool` puissant |
| Swarm | `swarm/orchestrator.nim` | Alpha | Architecture riche, mais dépend du LLM pour tout |
| Harness | `harness/integration.nim` | Alpha | Intégration complexe avec l’agent, risque de conflits de hooks |
| Cognitive | `cognitive/appliance.nim` | Alpha | Décomposition heuristique (mots-clés), pas de vraie planification LLM |
| Network | `network/server.nim` | **Stub** | Implémentation vide, juste des types |
| UI | `ui/human_interface.nim` | **Stub** | Boucle CLI basique, non connectée au harness |
| Security PQ | `security/quantum_crypto.nim` | **Stub/Unsafe** | Ne pas utiliser en production |
| Validation | `validation/json_schema.nim` | Stable | Sous-ensemble JSON Schema suffisant pour les outils |

---

## 6. Tests

- Répertoire `harness/tests/` avec `m4_bypass_corpus.nim`, `m4_bypass_runner.nim` : tests de sécurité sur le module M4. C’est un bon début.
- **Absence** de tests unitaires pour : providers, memory, tools, swarm, runtime.
- Pas de CI/CD visible (pas de `.github/workflows/` ni `.gitlab-ci.yml`).

---

## 7. Documentation existante

- `GUIDE_FR.md` (1405 lignes) : guide pédagogique excellent.
- `MANUEL_NIMAGENT.md` (8472 lignes) : manuel exhaustif avec chapitres.
- `.codebase-wiki/` : wiki auto-maintenu initialisé, mais **pages entity vides** (toutes en mode "to be discovered"). L’ingest a été fait aujourd’hui mais sans enrichissement sémantique.

---

## 8. Recommandations (sans modification du code)

1. **Documenter le statut de chaque module** (fait via `SDK_STATUS.md`).
2. **Ajouter un avertissement capital** sur `quantum_crypto.nim` dans le README et SECURITY.
3. **Clarifier la présence de `src_svg/`** : est-ce une archive ? une branche ? doit être supprimé ou documenté.
4. **Enrichir `.codebase-wiki/`** : les pages entity devraient refléter les responsabilités réelles (ex: `memory` gère 9 sous-modules).
5. **Créer un manifeste `.nimble`** : indispensable pour un SDK Nim (dépendances, version, auteur).
6. **Étendre les tests** : couvrir au moins `providers/base`, `tools/registry`, `runtime/errors`.
7. **Ajouter un `.gitignore` global** pour `.ipynb_checkpoints/`, `*_memory.json`, logs, zip.
8. **Documenter les conflits de hooks possibles** : `harness/integration.nim` sauvegarde et remplace les hooks de l’agent ; plusieurs couches (Swarm + Letta + Sécurité + Harness) peuvent s’écraser mutuellement si on ne les chaîne pas dans le bon ordre.

---

*Audit rédigé sans modification du source.*
