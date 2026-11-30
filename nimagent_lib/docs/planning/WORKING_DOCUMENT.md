# Document de Travail — nimagent SDK

> **Date** : 2026-05-13  
> **Portée** : `src/` (Nim SDK agents IA)  
> **Statut** : revue sans modification du code  
> **Règles de gouvernance** :
> - **Harnais (`harness/`)** : prototype expérimental. Aucune modification proposée sans accord explicite. Le cœur (machine à états / M2 réservoir) est en cours de prototypage pour un nouveau modèle.
> - **Crypto** : l'intention de design est une double protection (clé AES-256 + chiffrement du code à la compilation). `quantum_crypto.nim` est une API placeholder ; la vraie implémentation PQ+AES est dans `harness/kyber_crypto.nim` (nécessite `-d:useKyber` + `nim_kyber` + `nimcrypto`). `harness/encryption.nim` est un stub base64. `harness/cognitive_crypto.nim` est une intégration cognitive non câblée au cycle principal.
> - Ce document ne prescrit aucune modification de code ; il établit le constat et les priorités.

---

## A) Ce qui est obligatoire de modifier

Ces points bloquent la sécurité, la portabilité ou la distribution du SDK. Ils doivent être traités avant toute publication ou usage en production.

### A1 — `core/security.nim` : validation par liste noire fragile
- **`isDangerousAction`** (l.91) utilise des sous-chaînes (`click`, `write`, `exec`). Contournable par simple substitution (`cl1ck`, `wr1te`, `ex3c`).
- **`validateParameters`** (l.72) ne canonise pas les chemins : `/etc/../etc/passwd` passe le test `startsWith("/etc")` si on strippe le trailing slash, mais la résolution réelle n'est pas vérifiée. Les liens symboliques ne sont pas suivis.
- **`containsPathTraversal`** (l.44) détecte `%2e%2e` mais ne décode pas les encodages multiples (`%252e%252e`).
- **`DefaultForbiddenPaths`** (l.35) contient `/home/argonaute/.claude` — chemin spécifique à l'environnement de développement, inutilisable pour d'autres utilisateurs.
- **Action obligatoire** : remplacer `isDangerousAction` par une whitelist d'outils sûrs, ou ajouter une canonisation de chemin (via `getCurrentDir()` + vérification absolue). Retirer le chemin personnel des constantes par défaut.

### A2 — `security/quantum_crypto.nim` : placeholder API mal identifié
- Ce module expose une API complète (types, constantes NIST, `generateKeyPair`, `encapsulate`, `sign`, `hybridEncrypt`) mais toutes les opérations cryptographiques sont remplacées par du remplissage pseudo-aléatoire (`rand(256)`).
- **`encryptWithSharedSecret`** fait un XOR simple avec réutilisation de clé (`i mod 32`).
- **Risque** : un utilisateur peut croire qu'il a du chiffrement post-quantique réel.
- **Action obligatoire** : ajouter un commentaire d'avertissement explicite en haut de fichier (`## ⚠️ PLACEHOLDER API — NE PAS UTILISER EN PRODUCTION`) et renvoyer systématiquement vers `harness/kyber_crypto.nim` + `-d:useKyber` comme voie de production.

### A3 — `tools/builtin/computer_control.nim` : dépendances système non vérifiées + chemins en dur
- Appels directs à `xdotool`, `scrot`, `tesseract` via `execCmdEx` sans vérification préalable de l'existence des binaires. Crash immédiat si non installés.
- Chemins screenshots en dur :
  - `/tmp/eve_vision.png` (l.94, paramètre par défaut `take_screenshot`)
  - `/tmp/stealth_vision_click.png` (l.133, `click_text_on_screen`)
  - `/tmp/stealth_vision_scrape.png` (l.173, `scrape_screen_text`)
- Risque d'écrasement mutuel si plusieurs agents tournent en parallèle.
- **Action obligatoire** : vérifier la présence des binaires au démarrage (avec fallback explicite). Externaliser les chemins temporaires dans `AgentConfig` ou une variable d'environnement `NIMAGENT_TMPDIR`.

### A4 — `src_svg/` : duplication massive de `src/`
- Répertoire `src_svg/` contient une copie quasi-complète de `src/` (mêmes fichiers, mêmes noms, mêmes modules).
- Risque : divergence silencieuse, confusion pour les contributeurs, double maintenance.
- **Action obligatoire** : supprimer ou archiver dans une branche git dédiée. Ajouter `.ipynb_checkpoints/` à `.gitignore` global (présent dans `src/` et `src_svg/`).

### A5 — Absence de manifeste `.nimble`
- Aucun fichier `nimagent.nimble` n'existe à la racine. Le SDK n'est pas packageable via `nimble`.
- **Action obligatoire** : créer `nimagent.nimble` avec métadonnées, version, description, et dépendances explicites (`std/httpclient`, `std/json`, `std/asyncdispatch`, `std/tables`, `std/strutils`, `std/os`, etc.).

---

## B) Les modifications prioritaires

Ces points ne bloquent pas immédiatement mais dégradent la robustesse et la maintenabilité.

### B1 — `agent.nim` : valeurs en dur dans `defaultConfig()`
- `model: "gpt-4o-mini"` (l.86) — devrait être `""` ou lu depuis une variable d'environnement.
- `actualKeepCount = 12` (l.223, dans `compactContext`) — seuil de rétention des messages récents non configurable.
- `threshold = 0.8 * limit` (l.215) — seuil de compaction non configurable.
- **Priorité** : externaliser dans `AgentConfig` (`compactThreshold`, `keepCount`, `defaultModel`).

### B2 — `Eve.nim` : chemins et modèle hardcodés
- `baseUrl = "http://localhost:1234/v1"`, `model = "crow-9b-heretic-4.6"` (l.10-11).
- `newSkillManager("/home/quentin/Library/Skills")` (l.14) — chemin absolu utilisateur.
- System prompt en dur (l.21).
- **Priorité** : remplacer par variables d'environnement (`LMSTUDIO_BASE_URL`, `LMSTUDIO_MODEL`, `EVE_SKILLS_PATH`) ou arguments CLI.

### B3 — `memory/basic_memory.nim` : logique de suppression glissante (orphans)
- `addMessage` (l.25) : si `messages[0].role == System`, supprime `messages[1]`. Si `messages[1]` était un `Assistant` avec `toolCalls`, et que `messages[2]` était `Tool`, le `Tool` est supprimé dans le `while` suivant mais l'`Assistant` reste orphelin (il a des `toolCalls` sans résultat `Tool`).
- **Priorité** : renforcer la logique pour garantir que tout `Assistant` avec `toolCalls` non vides est suivi d'au moins un `Tool` correspondant avant suppression.

### B4 — `agent_profiles.nim` : `profileComputerVision` désactive le harnais
- `setupProfile(profileComputerVision)` (l.109) met `forceJson = true` et **ne charge pas le harnais** (`enableHarness` non appelé) pour économiser le contexte.
- L'agent enregistre des outils OS (`mouse_click`, `keyboard_type`, `window_focus`, `execCmdEx`) sans supervision cognitive.
- **Priorité** : ajouter un avertissement explicite dans le profil (commentaire ou log) indiquant que `secNone` est dangereux avec ce profil, et que `secStandard` minimum est requis.
- Ce profil sera repensé dans le cadre du nouveau modèle de sécurité harnais.

### B5 — `swarm/orchestrator.nim` + `cognitive/appliance.nim` : polling actif
- `runStep` dans `appliance.nim` (l.95) attend sur le bus d'événements via `sleepAsync(100)` en boucle (`while not done`).
- `processQueue` dans `swarm/orchestrator.nim` utilise également une attente active.
- **Priorité** : remplacer le polling par un vrai mécanisme d'événement async (Future complété par le bus, ou `asyncCondition`).

### B6 — `letta.nim` : wrappers de sécurité non vérifiés
- Référence `safeGetEmbedding`, `safeAddDocument`, `safeSearch` — wrappers définis dans `memory/vector.nim`. Vérifier qu'ils sont bien exportés et accessibles selon l'ordre d'import dans `nimagent.nim`.

---

## C) Les utilisations de modules mal implémentés ou non implémentés

| Module | Fichier | Problème | Statut |
|--------|---------|----------|--------|
| **Network Server** | `network/server.nim` | Stub vide. Types définis, aucune implémentation HTTP. | ❌ Stub |
| **UI CLI** | `ui/human_interface.nim` | Boucle CLI basique, non connectée au harnais ni au cycle ReAct. | ❌ Stub |
| **Harnais M17** | `harness/m17_world_state.nim` | Modèle RNN/LSTM world state sophistiqué, mais **jamais importé** par `harness/integration.nim`. | ⚠️ Orphelin |
| **Harnais épistémique** | `harness/epistemic_policy.nim` | Défini, non câblé au cycle M1-M7. | ⚠️ Orphelin |
| **Harnais contradiction** | `harness/contradiction_detector.nim` | Défini, non câblé. | ⚠️ Orphelin |
| **Harnais uncertainty** | `harness/uncertainty_estimator.nim` | Défini, non câblé. | ⚠️ Orphelin |
| **Harnais regulation** | `harness/internal_regulation.nim` | Défini, non câblé. | ⚠️ Orphelin |
| **Harnais learning valuation** | `harness/learning_valuation.nim` | Défini, non câblé. | ⚠️ Orphelin |
| **Harnais meta control** | `harness/meta_control.nim` | `MetaM7` est défini inline dans `orchestrator.nim`, pas importé depuis ce module. | ⚠️ Orphelin |
| **Harnais crypto cognitive** | `harness/cognitive_crypto.nim` | Intégration Kyber+V1-V5 sophistiquée, mais **non câblée** au cycle principal. | ⚠️ Orphelin |
| **Dashboard (x3)** | `harness/dashboard.nim`, `harness/dashboard_pro.nim`, `network/dashboard.nim` | Trois implémentations séparées de dashboards. | 🔴 Duplication |
| **Télémetrie (x2)** | `harness/m9_telemetry.nim`, `harness/m14_telemetry.nim` | Deux modules quasi-redondants. | 🔴 Duplication |
| **Crypto (x4)** | `security/quantum_crypto.nim`, `harness/kyber_crypto.nim`, `harness/cognitive_crypto.nim`, `harness/encryption.nim` | Quatre modules crypto sans hiérarchie claire. Seul `kyber_crypto.nim` est productif (sous `-d:useKyber`). | 🔴 Duplication / Confusion |
| **Providers** | `providers/gemini.nim`, `anthropic.nim`, `lmstudio.nim`, `llamacpp.nim`, `ollama.nim` | Structure probablement similaire à `openai_compatible.nim` mais non audités en détail. Certains peuvent contenir des stubs. | 🟡 À vérifier |
| **Config checkpoints** | `.ipynb_checkpoints/config-checkpoint.nim` | Copie exacte de `config.nim`. | 🔴 Artefact |

### Câblage du harnais — État actuel
L'`harness/integration.nim` câble explicitement :
- **M1** (Router) → `beforeInference`
- **M2** (State) → via `orchestrator.executeCycle`
- **M3** (Gate) → via `orchestrator.executeCycle`
- **M4** (Stop) → via `orchestrator.executeCycle` + `beforeToolCall`
- **M5** (Learning) → `onCycleEnd` (sauvegarde poids)
- **M6** (Episodic) → `onCycleEnd` (log d'épisode)
- **M16** (SPA) → `onCycleEnd` (encodage hypervecteur)
- **M7** (Meta) → défini inline dans `orchestrator.nim`, pas dans `meta_control.nim`

Les modules orphelins (M17, épistémique, contradiction, uncertainty, regulation, learning valuation, crypto cognitive) sont des **prototypes avancés** qui ne sont pas encore intégrés car le cœur du harnais (machine à états / M2 réservoir) est en cours de reformulation pour un nouveau modèle. Ils doivent rester en l'état jusqu'à nouvel ordre.

> **Note** : un modèle de sécurité standard sera bien présent dans le harnais, mais son fonctionnement sera différent de la sécurité SDK standalone. La conception exacte est encore en réflexion. Le `secNone` actuel est un état transitoire pendant ce travail de design.

---

## D) Les parties du code refactorisables

Ces refactorings améliorent la DRY-ness et la testabilité sans changer la logique métier.

### D1 — Fusionner les 3 dashboards intelligemment
Les trois dashboards ne servent pas la même couche. Fusionner en gardant la meilleure partie de chacun :
- **Base** : `harness/dashboard.nim` — HTML cockpit intégré (`Scaphandre Cockpit`) avec barres V1-V5. Garder tel quel.
- **Ajouter depuis `dashboard_pro.nim`** : endpoints `/api/stats`, `/api/learning`, `/api/history` (cycle stats, M5 learning, 100 derniers cycles JSON).
- **Ajouter depuis `network/dashboard.nim`** : port-scanning dynamique (`initialPort` + 0..9 fallback), handler chronos placeholder, décompte de requêtes.
- **Architecture finale** : un seul module `dashboard.nim` avec 3 modes : `html` (cockpit UI), `api` (JSON endpoints), `swarm` (port dynamique + chronos compat).

### D2 — Fusionner les 2 télémetries (M14 dans M9)
- **M9** apporte : infrastructure TCP socket binaire (`TelemetryPacket`), commandes serveur (`scPause`, `scResume`, `scReconfigure`, `scShutdown`), logique de reconnexion avec backoff, file d'attente d'écriture.
- **M14** apporte : format de paquet binaire compact fixe (64 bytes, packed struct), seuils d'alerte comportementale (`AlertThresholds`), buffer circulaire thread-safe, UDP fire-and-forget, quantification V1-V5 sur 16 bits.
- **Fusion** : prendre l'infrastructure M9 (TCP + commandes + reconnexion) et y intégrer le format de paquet M14 (64-byte fixed) + les alertes comportementales + le buffer circulaire.

### D3 — Extraire `HarnessConfig`
- Dans `harness/orchestrator.nim`, les seuils (`baseline = 0.5`, `surpriseThreshold = 0.95`, `cycle_timeout = 30.0`, `max_cycles = 1000`) sont en dur.
- Extraire un type `HarnessConfig` dédié et l'injecter dans `initHarnessOrchestrator()`.
- Cela facilitera les tests paramétriques du harnais.

### D4 — Unifier la validation sécurité
- `core/security.nim` (validation technique), `harness/action_validator.nim` (validation harnais), `agent_profiles.nim` (HITL), et `harness/integration.nim` (HITL + cognitive) dupliquent la logique `initGenericValidator()` + `isDangerousAction()` + prompt `stdin.readLine()`.
- Créer un module `security/validation.nim` unique avec une API `validateAction(toolName, args, level)` appelée par tous les consommateurs.
- **Note** : ne pas toucher au harnais ; refactoriser uniquement `core/security.nim` + `agent_profiles.nim`.
- **Attendre le nouveau modèle de sécurité harnais avant de refactoriser la couche sécurité — le design exact est en cours.**

### D5 — Extraire `computer_control` + `ocr` + `browser` en module `automation/`
- Créer une abstraction `PlatformAutomation` (Linux/xdotool, macOS/cliclick, Windows/AutoIt) pour isoler les dépendances système.
- Les chemins temporaires et les vérifications de binaires iraient dans cette abstraction.

### D6 — Découper `harness/integration.nim`
- La proc `enableHarness` fait 4 choses : sauvegarde hooks, désactive sécurité SDK, installe 3 hooks, configure M5/M6/M16.
- Découper en `installBeforeInferenceHook`, `installBeforeToolCallHook`, `installOnCycleEndHook` pour testabilité unitaire.
- **Note** : à faire seulement si le propriétaire du harnais valide ; sinon, documenter l'intention.

### D7 — Supprimer `src_svg/` et `.ipynb_checkpoints/`
- Archiver `src_svg/` dans une branche git `archive/svg-version` si historique utile, puis supprimer de `main`.
- Ajouter `.ipynb_checkpoints/` à `.gitignore`.

---

## E) Les améliorations prioritaires à apporter

Ces améliorations augmentent la qualité, la couverture de tests et l'expérience développeur.

### E1 — Tests unitaires
- Aucun test n'existe hors de `harness/tests/m4_bypass_*.nim`.
- **Priorité haute** : ajouter `tests/test_agent.nim`, `tests/test_memory.nim`, `tests/test_tools.nim`, `tests/test_providers_mock.nim`.
- Les providers peuvent être testés avec un mock HTTP (intercepter `httpclient` ou injecter un `MockProvider` héritant de `LLMProvider`).

### E2 — Macro `llmTool` : extension des types
- Actuellement, `llmTool` ne gère que `int`, `float`, `bool`, `string`, `seq`, `JsonNode`.
- Les objets Nim, enums, tuples, et `Option[T]` sont mappés vers `string` par défaut, ce qui casse l'inférence JSON Schema.
- **Priorité moyenne** : ajouter le support des enums (liste `enum` → JSON Schema `enum`) et des objets (champs récursifs).

### E3 — Mémoire vectorielle : connecteur externe
- `memory/vector.nim` utilise uniquement `InMemoryStore` (cosine similarity en mémoire).
- **Priorité moyenne** : ajouter un connecteur ChromaDB, Qdrant, ou SQLite avec extension vectorielle pour la persistance et la scalabilité.

### E4 — Swarm : mécanisme d'événement async
- Remplacer le polling `sleepAsync(100)` par un `Event` async ou un `Future` complété par le bus de messages.
- Cela réduira la charge CPU et la latence de réponse des sub-agents.

### E5 — Cognitive Appliance : décomposition intelligente
- `decompose` (l.50 de `appliance.nim`) fait du splitting par mots-clés (`build` → 6 steps, `review` → 4 steps).
- **Priorité moyenne** : remplacer par un appel LLM (décomposition dynamique) ou un système de templates paramétrés par domaine.

### E6 — Compaction de contexte : compteur de tokens précis
- `countTokens` fallback dans `providers/base.nim` fait `text.len div 4`.
- Sous-estime fortement les langues non-anglaises et les tokens spéciaux (code, symboles).
- **Priorité moyenne** : intégrer un compteur tiktoken-like (ou appel provider) si disponible, avec fallback `len div 4` documenté.

### E7 — Modalités non utilisées
- `AgentModality` définit `modSound`, `modSoundToSound`, `modVisionToVision` (l.52-56 de `agent.nim`).
- Seuls `modText` et `modVision` sont référencés dans le code.
- **Priorité faible** : soit implémenter les modalités audio/vidéo, soit les retirer de l'enum pour réduire la surface API.

### E8 — `cfgProvider` : choix de provider post-compilation
- `cfgProvider` est défini dans l'enum (l.70) mais `applyRuntimeConfig` ne le gère pas encore.
- **Intention de design** : permettre de compiler un agent qui conserve le choix du provider à la post-compilation (ex: basculer entre Ollama local et OpenAI cloud via JSON `applyRuntimeConfig`). Implique de stocker plusieurs configurations provider et de basculer selon la directive reçue.
- **Priorité faible** : implémenter la logique d'inventory/switch de providers, ou retirer la valeur jusqu'à ce qu'elle soit supportée.

### E8bis — `cfgHarness` : statut incertain
- `cfgHarness` est défini dans l'enum mais le rôle exact est incertain.
- Décision : l'activation du harnais NE DOIT PAS être possible post-compilation (le harnais doit être compilé en dur). `cfgHarness` n'a donc pas d'intérêt en l'état.
- **Action** : supprimer `cfgHarness` de l'enum `ConfigFeature` ou le marquer comme `deprecated` / `ignored` pour éviter toute confusion.

### E9 — CI/CD
- Aucun `.github/workflows/` ni `.gitlab-ci.yml`.
- **Priorité moyenne** : ajouter un workflow qui fait `nim check` sur tous les fichiers `.nim`, et `nim c` sur `Eve.nim` + `nimagent.nim`.

---

## F) Annexe — Logique de construction des agents (patterns retenus)

Cette section documente les **patterns minimaux** pour construire les types d'agents variés, sans modifier le code.

### F1 — Agent généraliste (minimal)
```nim
import nimagent
let provider = newOllamaProvider()
let agent = newAgent("A", provider, config = defaultConfig())
echo await agent.chat("Bonjour")
```
**Fichiers** : `nimagent.nim` (façade), `agent.nim` (ReAct).

### F2 — Agent automation navigateur (Computer Vision)
```nim
import nimagent
let a = newAgent("Vision", provider)
a.addModality(modVision)        # injecte take_screenshotTool + hooks
# Enregistrer manuellement les outils OS si besoin
```
**Fichiers** : `agent_profiles.nim` (l.25), `tools/builtin/computer_control.nim`.
**Piège** : `profileComputerVision` désactive le harnais et met `forceJson = true`. L'agent exécute `xdotool` / `scrot` sans supervision cognitive. Toujours utiliser `secStandard` minimum.

### F3 — Agent swarm exécutable
```nim
import nimagent
let cap = newCognitiveAppliance(agent, enableSwarm = true)
let task = cap.decompose("Build API", "")
await cap.runTask(task)
```
**Fichiers** : `cognitive/appliance.nim` (décomposition heuristique + délégation swarm).
**Piège** : `runStep` attend sur le bus via `sleepAsync(100)` en boucle (polling actif).

### F4 — Agent exécutable non-reconfigurable
- Par défaut, `Agent.allowedRuntimeConfigs` est un `set[ConfigFeature]` vide.
- `applyRuntimeConfig` rejette toute modification JSON non autorisée.
- Compiler : `nim c -d:release src/Eve.nim`, distribuer le binaire. Aucune reconfiguration post-compilation.

### F5 — Deep agent reconfigurable
```nim
agent.allowedRuntimeConfigs = {cfgSecurity, cfgModel, cfgVision}
```
**Fichiers** : `agent.nim` (l.147).
**Limitation** : `cfgProvider` et `cfgHarness` sont définis mais non gérés.

---

## G) Annexe — Architecture Crypto (design intent)

Le SDK prévoit une **double protection** :
1. **AES-256** : chiffrement symétrique rapide des données (intention : via `nimcrypto` / `harness/kyber_crypto.nim`).
2. **Code cipher** : chiffrement du code/binaire à la compilation (intention : couche de protection du binaire compilé, à documenter dans le pipeline de build).

**État actuel** :
- `security/quantum_crypto.nim` : API placeholder (NIST ML-KEM / ML-DSA / SLH-DSA). Toutes les fonctions sont des stubs avec `rand(256)`.
- `harness/kyber_crypto.nim` : implémentation réelle **conditionnelle** (`when defined(useKyber)`). Nécessite les packages `nim_kyber` et `nimcrypto`. Dérive AES-256 depuis le secret partagé Kyber via SHA3-256. Compteurs d'opérations auditables.
- `harness/encryption.nim` : stub base64 (pas de vrai chiffrement sans `nimcrypto`).
- `harness/cognitive_crypto.nim` : moteur de chiffrement adaptatif piloté par V1-V5 (non câblé au cycle principal).

**Voie de production** : compiler avec `-d:useKyber` et installer `nim_kyber` + `nimcrypto`. Utiliser `harness/kyber_crypto.nim` pour l'échange de clés et la dérivation AES-256. Marquer `quantum_crypto.nim` comme API placeholder uniquement.

---

## H) Philosophie de compilation

> Nim produit des binaires natifs légers, rapides et autonomes. C'est un pilier du SDK.

- **Compilation unique = règle par défaut**. L'agent compilé est figé : provider, modèle, harnais, outils sont inscrits dans le binaire. Point de vente principal du SDK.
- **Reconfiguration post-compilation = option spécifique**. `allowedRuntimeConfigs` permet de changer la sécurité, le modèle, la vision, le heartbeat — mais uniquement si l'autorisation est compilée en dur. Ce n'est pas la norme.
- **Harnais = jamais activable post-compilation**. Si le harnais est requis, il doit être compilé en dur (`enableHarness` appelé au build). Pas de runtime toggle pour un module expérimental aussi profond.
- **Conseil** : créer un agent figé pour la distribution, un agent reconfigurable pour le développement. Ne jamais mixer les deux dans un même binaire de production.
