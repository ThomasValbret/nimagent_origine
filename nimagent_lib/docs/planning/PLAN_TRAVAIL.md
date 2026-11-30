# Plan de Travail — nimagent SDK

> Date: 2026-05-13 | Basé sur l'audit technique complet

---

## A) Modifications obligatoires

1. **~~Corriger `tools/builtin/browser_automation.nim`~~** (Fait)
   - Remplacer `@agent_tool` par `agentTool` (ou renommer la macro)
   - OU utiliser `llmTool` comme dans les autres modules d'outils

2. **~~Compléter `tools/builtin.nim`~~** (Fait)
   - Ajouter `computer_control`, `browser_automation`, `ocr` aux imports/exports
   - Sinon les outils OS sont invisibles via `import nimagent`

3. **Supprimer/réorganiser `src_svg/`**
   - Archive dans une branche git ou suppression pure
   - Risque critique de divergence et confusion

4. **Ignorer `.ipynb_checkpoints/`**
   - Ajouter au `.gitignore` racine

---

## B) Modifications prioritaires

1. **Sécurité du harnais — `harness/integration.nim`**
   - Ne **pas** forcer `agent.securityLevel = secNone`
   - Sauvegarder le niveau original et le restaurer en cas d'exception dans le hook
   - Ajouter un mécanisme de "fallback security" si le cycle M1-M7 crashe

2. **`security/quantum_crypto.nim`**
   - Ajouter un `static: error("STUB: do not use in production")` en haut du fichier
   - OU déplacer dans `experiments/quantum_crypto_stub.nim`
   - Documenter explicitement que c'est un placeholder

3. **`swarm/swarm_tools.nim` — Variable globale**
   - Remplacer `globalOrchestrator` par une `Table[string, Orchestrator]` indexée par agent ID
   - OU passer l'orchestrateur en paramètre de `enableSwarm`

4. **Sécurité `core/security.nim`**
   - Remplacer les sous-chaînes par des regex canoniques
   - Ajouter `realPath()` ou `normalizePath()` avant vérification des chemins
   - Gérer les liens symboliques

5. **`Eve.nim` chemin absolu**
   - Utiliser `getEnv("HOME") / ".local/share/nimagent/skills"` ou argument CLI

---

## C) Modules mal implémentés ou non utilisés

| Module | Problème | Statut |
|--------|----------|--------|
| `network/server.nim` | Stubs vides, pas de routes HTTP | Non implémenté |
| `ui/human_interface.nim` | Boucle CLI basique, non connectée au harnais | Non implémenté |
| `security/quantum_crypto.nim` | PRNG, faux clés, danger production | Stub dangereux |
| `harness/m14_telemetry.nim` | Existe mais `orchestrator.nim` l'importe sans l'utiliser | Orphelin |
| `harness/m9_telemetry.nim` | Double emploi avec m14 | Orphelin / redondant |
| `harness/dashboard_pro.nim` | Pas audité, probablement non connecté | Inconnu |
| `harness/kyber_crypto.nim` | Autre stub crypto dans harness/ | Doublon avec security/quantum_crypto |
| `harness/cognitive_crypto.nim` | Probablement expérimental | Inconnu |
| `memory/prospective.nim` | Pas audité en profondeur | Alpha, manque de consolidation |
| `memory/procedural.nim` | Pas audité en profondeur | Alpha |
| `cognitive/appliance.nim` | Décomposition heuristique (mots-clés), pas de vraie planification LLM | Alpha, limité |

---

## D) Parties refactorisables

1. **`providers/` — Unifier la construction JSON**
   - OpenAI, LMStudio, Ollama, Anthropic, Gemini, llama.cpp ont chacun leur propre logique de sérialisation JSON des messages
   - **Refactor**: extraire `formatMessageToJson(msg: Message): JsonNode` dans `providers/base.nim`
   - Réduction de ~400 lignes de duplication

2. **`harness/` — ID formatting**
   - `formatId` et `intToStrBuf` dans `orchestrator.nim` supprimer (dead code) ou corriger
   - Utiliser `strutils.align` ou `std/format` si jamais nécessaire

3. **`agent_profiles.nim` — Prompts en dur**
   - Extraire les prompts système dans des fichiers `.md` ou `.json` externes
   - Charger via `readFile` au setup du profil
   - Permet de modifier les profils sans recompilation

4. **`harness/orchestrator.nim` — Valeurs magiques**
   - Extraire `max_cycles`, `cycle_timeout`, `effort_budget` dans `AgentConfig` ou un objet `HarnessConfig`
   - Permettre la configuration post-compilation

5. **`core/security.nim` + `harness/action_validator.nim`**
   - Fusionner en un seul moteur de validation avec niveaux de granularité
   - Éviter la double implémentation des forbidden paths

---

## E) Améliorations prioritaires

1. **Tests unitaires**
   - `tests/test_tools_registry.nim` — vérifier macro `llmTool` avec types variés
   - `tests/test_memory_basic.nim` — sliding window, sérialisation JSON
   - `tests/test_providers_mock.nim` — mock HTTP pour tester le cycle ReAct sans LLM
   - `tests/test_security.nim` — fuzzing des injections et path traversals

2. **Manifeste `.nimble`**
   - Créer `nimagent.nimble` avec dépendances: `httpclient`, `json`, `asyncdispatch`
   - Si Chronos est supporté, documenter le flag `useChronos`

3. **Approximation `countTokens`**
   - Emballer `tiktoken` ou un tokenizer simple (BPE approximatif)
   - Ou utiliser l'endpoint `/tokenize` des providers qui le supportent

4. **Sauvegarde atomique des mémoires**
   - `saveToDisk` dans `basic_memory.nim` et `harness/integration.nim` écrivent directement sur le fichier existant
   - Risque de corruption si crash pendant l'écriture
   - **Fix**: écrire dans `.tmp`, puis `moveFile`

5. **Documentation inline du harnais**
   - Chaque module M1-M7 a un header explicatif riche — c'est excellent
   - Mais il manque un diagramme d'interaction entre les hooks `agent.hooks` et le harnais
   - Ajouter un schéma ASCII dans `harness/README_HARNESS.md`

6. **Streaming**
   - `generateStream` est déclaré dans `base.nim` mais aucun provider ne l'implémente réellement
   - Le provider OpenAI pourrait implémenter SSE parsing

---

## F) Actions immédiates (si tu veux avancer sans attendre)

| Action | Temps estimé | Fichier concerné |
|--------|--------------|------------------|
| ~~Fix `@agent_tool` → `llmTool`~~ | 15 min | `tools/builtin/browser_automation.nim` | ✅ |
| ~~Ajouter exports manquants dans `builtin.nim`~~ | 2 min | `tools/builtin.nim` | ✅ |
| Supprimer `src_svg/` et add .gitignore | 5 min | Racine |
| Extraire prompts en `.md` | 30 min | `agent_profiles.nim` + nouveau dossier `profiles/` |
| Ajouter `nimagent.nimble` | 10 min | Racine |
| Documenter le harnais comme prototype | 10 min | `harness/README_HARNESS.md` |
| Écrire 3 tests unitaires basiques | 1h | Nouveau dossier `tests/` |

---

*Ce plan reste un document de travail vivant. Mettre à jour après chaque itération de refactoring.*
