# SDK Review Report - NimAgent (StealthWorker)

**Date :** 2026-05-13
**Statut :** Analyse en cours (Lecture seule)

---

## 1. Architecture & Cohérence Générale

### 🔍 Points de Vigilance : Doublons et Shims
- **Problème :** Présence de doublons dans `src/utils/` et `src/utils/compat/`. 
  - `async_compat.nim` et `json_compat.nim` existent en deux exemplaires.
- **Risque :** Confusion lors des imports, difficulté de maintenance.
- **Suggestion :** Finaliser la migration vers `src/utils/` et supprimer le dossier `compat/` une fois que tous les modules (`harness`, `swarm`) pointent vers la racine.

### 🔍 Système de Sécurité (SDK vs Harnais)
- **Problème :** Duplication de la logique de détection entre `src/core/security.nim` et `src/harness/action_validator.nim`.
  - `action_validator.nim` est beaucoup plus robuste (détection d'homoglyphes unicode, encodages base64 imbriqués).
  - `core/security.nim` est une version simplifiée.
- **Risque :** Un agent "simple" est moins bien protégé qu'un agent "harnaché".
- **Suggestion :** Faire de `core/security.nim` le socle commun et laisser `action_validator.nim` ajouter la couche de validation cognitive (V1-V5).

---

## 2. Analyse par Domaine (Review Globale)

### 🧩 LLM Providers (`src/providers/`)
- **Performance :** L'instanciation systématique de `newHttpCompatClient` à chaque requête (`openai_compatible.nim:24`) crée un overhead inutile.
- **Dureté des types :** L'utilisation de `ValueError` pour les erreurs API manque de précision pour une gestion d'erreurs granulaire (ex: différencier un timeout d'une erreur de quota).
- **Configuration :** Le modèle d'embedding est codé en dur, ce qui empêche l'utilisation de modèles locaux optimisés via LM Studio ou Ollama.

### 📓 Système de Mémoire (`src/memory/`)
- **Amnésie Visuelle :** Les procédures `saveToDisk` et `loadHistoryFromDisk` ne gèrent pas le champ `images` des messages. Un agent Vision perd ses captures d'écran après redémarrage.
- **Stabilité du Système :** La fenêtre glissante (`addMessage`) pourrait supprimer des messages système cruciaux si `maxMessages` est trop petit.

### 🐝 Orchestration Swarm (`src/swarm/`)
- **Goulot d'étranglement :** Le `sharedContext` construit dans `orchestrator.nim` agrège tout le `memoryBridge` sans limite. Sur de longs cycles, cela risque d'excéder la fenêtre de contexte des sous-agents.
- **Réactivité :** La boucle de dispatch (`runDispatchLoop`) manque de pauses adaptatives, risquant de consommer du CPU inutilement en cas d'indisponibilité d'agents.

### 🛠️ Registre d'Outils (`src/tools/`)
- **Limites de la Macro `llmTool` (Exemple) :** 
  - Si on définit `proc process(items: seq[string])`, la macro génère un schéma `{"type": "string"}`. 
  - L'appel échouera car il tentera un `.getStr()` sur un tableau JSON. 
  - **Besoin :** Support des types `seq`, `JsonNode` et `Table`.

### 📊 Network & Dashboard (`src/network/`)
- **Note :** Module mis de côté (obsolète/inutilisable en l'état).

---

## 3. Nouveaux Besoins : Configuration Post-Compilation
- **Objectif :** Rendre l'agent modifiable sans recompilation (comme les agents Frontier).
- **Options ciblées :** 
  - `securityLevel`
  - `provider` (API Key, BaseURL, Model)
  - `modalities` (Activer/Désactiver la vision dynamiquement).
- **Piste technique :** Implémentation d'un loader `config.json` ou support étendu des variables d'environnement dans `src/config.nim`.

---

## 4. Améliorations de Performance & Sécurité (Tamisage)

### Validation Sélective (secCognitif)
- **Observation :** Actuellement, `secCognitif` lance un appel LLM pour *toute* action.
- **Suggestion :** Ajouter un filtre "Fast-Path" pour les outils jugés `safe` (ex: `time_now`, `get_mouse_pos`) afin de ne déclencher la réflexion coûteuse que sur les actions modifiant l'état (`write`, `click`, `exec`).

---

## 4. Prochaines Étapes suggérées
1. Unifier les utilitaires de compatibilité.
2. Synchroniser les niveaux de sécurité entre le SDK de base et le Harnais.
3. Corriger le calcul de tokens pour la compaction.
