# Audit Technique du SDK nimagent

> Date: 2026-05-13 | Portée: src/ (excl. src_svg/) | Statut: revue sans modification du code

---

## 1. Compilation

| Fichier | Statut | Note |
|---------|--------|------|
| `src/nimagent.nim` | ✅ Compile | Point d'entrée public, imports sans erreur |
| `src/Eve.nim` | ✅ Compile | Exemple d'agent, binaire ~2.4Mo |
| `src/tools/builtin/browser_automation.nim` | ✅ **Corrigé** | Utilisait `@agent_tool`, utilise maintenant `llmTool`. |

`browser_automation.nim` est désormais correctement exporté par `tools/builtin.nim`.

### ✅ Bug de nommage macro (Corrigé)
Le nom de la macro pragma a été unifié. `browser_automation.nim` utilise désormais `llmTool` de manière standard, ce qui résout les problèmes de compilation.

### ✅ Export complété dans `tools/builtin.nim` (Corrigé)
`tools/builtin.nim` exporte désormais la quasi-totalité des modules d'outils (`ocr`, `browser_automation`, `gmail`, `obsidian`, etc.). 
Note : `computer_control.nim` requiert toujours un opt-in volontaire de par ses dépendances X11, ce qui est le comportement voulu.

---

## 2. Bugs Logiques

### 2.1 `harness/orchestrator.nim` — `formatId` corrompt le préfixe
Ligne 148-162. `intToStrBuf` écrit les chiffres à l'indice 0 du buffer, écrasant le préfixe qui vient d'être copié. Les IDs générés auront le préfixe tronqué/remplacé.

Heureusement, `formatId` est déclaré mais **jamais appelé** dans le code actuel (dead code).

### 2.2 `harness/integration.nim` — Désactivation forcée de la sécurité
Ligne 37:
```nim
agent.securityLevel = secNone
```
Le harnais désactive complètement la sécurité de l'agent pour "prendre le relais". Si `beforeToolCall` du harnais lève une exception ou a un bug, l'agent exécute des outils sans AUCUNE validation.

### 2.3 `swarm/swarm_tools.nim` — Variable globale `globalOrchestrator`
Ligne 15 et 203:
```nim
var globalOrchestrator*: Orchestrator = nil
```
Si plusieurs agents appellent `enableSwarm()`, le dernier écrase le précédent. Pas de support multi-instance propre.

### 2.4 `memory/letta.nim` — Import circulaire avec `agent`
Importe `../agent` en milieu de fichier. Fonctionne avec le compilo Nim (circular imports tolérés) mais fragilise la maintenance.

### 2.5 `core/security.nim` — Blacklist par sous-chaîne fragile
`isDangerousAction` vérifie `click`, `write`, `exec` en sous-chaîne. Contournable par `wr1te`, `cl1ck`, etc. `validateParameters` ne canonise pas les chemins (liens symboliques, `//etc/passwd`).

### 2.6 `security/quantum_crypto.nim` — Stub dangereux
Génère des "clés PQC" avec `rand(256)` (PRNG non cryptographique). Aucun vrai ML-KEM/ML-DSA. Risque: un utilisateur peut croire que ses communications sont post-quantiques.

### 2.7 `providers/base.nim` — `countTokens` approximatif
```nim
return text.len div 4
```
Peut sous-estimer de 50% certains textes (tokenizers GPT-3/4 ~1-6 chars/token). La compaction de contexte risque de ne pas se déclencher assez tôt.

### 2.8 `agent.nim` — `compactContext` ignore les messages `Tool`
Le mécanisme de sliding window dans `basic_memory.nim` tente de préserver les chaînes Assistant→Tool, mais `compactContext` résume les messages en gardant les `actualKeepCount` derniers sans vérifier la cohérence des tool calls restants.

---

## 3. Code en dur (Hardcoded)

| Fichier | Valeur dure | Impact |
|---------|-------------|--------|
| `Eve.nim` | `"crow-9b-heretic-4.6"` | Modèle non portable |
| `Eve.nim` | `"/home/quentin/Library/Skills"` | Chemin absolu, ne fonctionne que sur ta machine |
| `agent.nim` | `actualKeepCount = 12` | Niveau de compactification arbitraire |
| `harness/orchestrator.nim` | `max_cycles = 1000`, `cycle_timeout = 30.0` | Pas configurable sans recompilation |
| `harness/m1_router.nim` | `urgencyBoost = v5 * 0.3` | Constante magique non paramétrable |
| `agent_profiles.nim` | Prompts système en dur (français/anglais) | ~500 tokens en dur par profil |
| `config.nim` | `model = "gpt-4o-mini"` | Modèle par défaut hardcodé |
| `providers/` | URLs d'API en dur | Pas de découverte dynamique |
| `swarm/swarm_tools.nim` | `"eve"` comme ownerId | Hardcodé dans les outils swarm |
| `tools/builtin/computer_control.nim` | Commandes `xdotool` | Dépendance Linux/X11 uniquement |

---

## 4. Code mort / Duplications

### 4.1 `src_svg/` — Duplication massive
Répertoire quasi-identique à `src/`. Risque de divergence, confusion contributeurs.

### 4.2 `.ipynb_checkpoints/` — Artefacts Jupyter
Présent dans `src/` et `src_svg/`. Doit être ignoré par `.gitignore`.

### 4.3 `harness/orchestrator.nim` `formatId` — Dead code
Déclaré mais jamais appelé dans le cycle `executeCycle`.

### 4.4 `harness/hard_stop.nim` — `triggerVeto` jamais appelé
Définit `{.noreturn.}` mais n'est invoqué nulle part.

### 4.5 `network/server.nim` et `ui/human_interface.nim` — Stubs vides
Implémentation minimale, pas fonctionnelle.

### 4.6 Double logique de sécurité
- `core/security.nim` (blacklist)
- `harness/action_validator.nim` (réutilise `core/security` + ajoute V1-V5)
- `harness/hard_stop.nim` (forbidden paths encore)
Trois modules vérifient les mêmes types de contraintes sans coordonnement.

### 4.7 Double télémétrie
`harness/m14_telemetry.nim` et `harness/m9_telemetry.nim` coexistent avec des objectifs similaires.

### 4.8 `cognitive/security_check.nim` vs `harness/action_validator.nim`
Les deux font de la validation cognitive mais l'un est appelé par `agent_profiles.nim` et l'autre par `harness/integration.nim`.

---

## 5. Architecture du SDK — Construction d'agents

### 5.1 Pattern minimal (chat simple)
```nim
import nimagent
let provider = newOllamaProvider()
let agent = newAgent("Eve", provider, config = defaultConfig())
waitFor agent.chat("Bonjour")
```

### 5.2 Pattern Agent exécutable non reconfigurable
```nim
import nimagent
let provider = newLMStudioProvider(baseUrl="http://localhost:1234/v1")
var cfg = defaultConfig()
cfg.allowedRuntimeConfigs = {}  # Aucune config post-compilation
let agent = newAgent("Frozen", provider, config = cfg)
```

### 5.3 Pattern Swarm exécutable
```nim
import nimagent
let agent = newAgent("Eve", provider, config = defaultConfig())
agent.enableSwarm(maxAgents = 3)
# Enregistre automatiquement les outils swarm
```

### 5.4 Pattern Deep Agent reconfigurable
```nim
import nimagent
let agent = newAgent("Deep", provider)
agent.allowedRuntimeConfigs = {cfgSecurity, cfgHeartbeat, cfgProvider}
agent.enableSwarm()
agent.enableLetta()  # Auto-édition mémoire
# Hooks de réflexion et sécurité cognitive installés par setupProfile
```

### 5.5 Pattern Browser Automation
**Statut actuel :** Le module `browser_automation.nim` a été corrigé (macro `llmTool`) et est désormais exporté par `builtin.nim`. L'agent peut l'utiliser nativement.

### 5.6 Pattern Computer Vision
Utilise `profileComputerVision` dans `agent_profiles.nim`. Attention: désactive le harnais, force `forceJson = true`, enregistre des outils OS (clavier/souris/screenshot sans HITL si `secNone`).

---

## 6. Logique du Harnais (Prototype)

Le harnais (M1-M7 + M16 SPA) est un **prototype de recherche** installé via remplacement des hooks de l'agent.

### Cycle M1-M7 (orchestrator.nim)
```
Observation o_t → M1(Router/V1) → M2(State/Vecteur 64D) → M3(Gate/Compétition politiques) → M4(Stop/Hard Stop) → Action
                                                              ↓
                                                        M5(Apprentissage PE)
                                                              ↓
                                                        M7(Meta: effort/budget)
```

### Intégration (integration.nim)
`enableHarness(agent)`:
1. Sauvegarde les hooks existants
2. **Force `agent.securityLevel = secNone`**
3. Installe `beforeInference` → cycle M1-M4 + spreading activation sémantique
4. Installe `beforeToolCall` → validation cognitive + HITL si nécessaire
5. Installe `onCycleEnd` → M5 learning + M6/M16 encoding + sauvegarde sur disque

### État V1-V5
Variables flottantes modulant tout le cycle: Précision, Arousal, Effort/Fatigue, Stress/Menace, Urgence. Valeurs initiales arbitraires (0.5, 0.3...), mises à jour heuristiquement.

### Séparation recommandée
Le harnais est **expérimental** et ne doit pas bloquer les fonctions de base du SDK. Il est correctement isolé dans `src/cognitive_harness/` mais son `enableHarness()` remplace les hooks critiques. Il devrait être marqué comme `⚠️ PROTOTYPE - NE PAS UTILISER EN PRODUCTION` dans la documentation.

---

## 7. Maturité par module

| Module | Fichier clé | Statut | Risque |
|--------|-------------|--------|--------|
| Façade | `nimagent.nim` | ✅ Stable | Exporte tout, compile |
| Agent | `agent.nim` | ✅ Stable | Core ReAct, hooks riches |
| Messages | `messages.nim` | ✅ Stable | Source de vérité |
| Providers / OpenAI | `openai_compatible.nim` | ✅ Stable | JSON généré manuellement |
| Providers / Ollama | `ollama.nim` | ✅ Stable | Retry intégré |
| Providers / LMStudio | `lmstudio.nim` | ✅ Stable | Wrapper léger OpenAI-compat |
| Memory / Basic | `basic_memory.nim` | ✅ Stable | Sliding window, persistance |
| Memory / Vector | `vector.nim` | ✅ Stable | Cosine similarity, InMemoryStore |
| Tools / Registry | `tools/registry.nim` | ✅ Stable | Macro `llmTool` puissante |
| Tools / Permissions | `tools/permissions.nim` | ✅ Stable | Flags de sécurité |
| Runtime / Errors | `runtime/errors.nim` | ✅ Stable | `AppError`, wrappers async |
| Config | `config.nim` | ✅ Stable | Env vars |
| Harness (M1-M7) | `harness/*.nim` | 🟡 **Prototype** | Logique heuristique, pas de tests, hooks dangereux |
| Security PQ | `security/quantum_crypto.nim` | ❌ **Stub/Unsafe** | PRNG, pas de vraie crypto |
| Network | `network/server.nim` | ❌ **Stub** | 4 proc, pas de routes |
| UI | `ui/human_interface.nim` | ❌ **Stub** | Boucle CLI basique |
| Browser Tools | `tools/builtin/browser_automation.nim` | ✅ **Corrigé** | Macro `llmTool` utilisée |
| Swarm | `swarm/*.nim` | 🟡 Alpha | Variable globale, pas de tests |
| Cognitive | `cognitive/*.nim` | 🟡 Alpha | Décomposition heuristique |

---

## 8. Tests

- `harness/tests/` : deux fichiers (`m4_bypass_corpus.nim`, `m4_bypass_runner.nim`) — tests de sécurité M4 uniquement
- **Aucun test** pour: providers, memory, tools, runtime, swarm, agents
- Pas de CI/CD visible

---

*Fin de l'audit technique.*
