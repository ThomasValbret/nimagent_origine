# Guide de Compilation — nimagent SDK

> Comment compiler le SDK, un agent standalone, ou un agent personnalisé.

---

## 1. Compilation rapide

### Agent de démonstration (Eve)
```bash
cd /home/quentin/Work/nim/nimagent_lib
nim c -r src/Eve.nim
```
Lance la boucle interactive d'Eve avec le provider LMStudio local.

### Vérification syntaxique (CI)
```bash
nim check src/nimagent.nim   # Façade SDK — doit passer
nim check src/Eve.nim        # Exemple — doit passer
nim check src/agent.nim      # Coeur ReAct
```

---

## 2. Compilation de la façade (bibliothèque)

```bash
nim c src/nimagent.nim
```
`nimagent.nim` est une façade qui exporte tous les modules. Elle ne contient pas de `main`.
Compile-la pour vérifier que l'ensemble des imports se résolvent.

---

## 3. Build release

```bash
nim c -d:release -d:ssl src/Eve.nim
```
| Flag | Effet |
|------|-------|
| `-d:release` | Optimisations, pas de `assert` actifs, binaire plus petit et rapide |
| `-d:ssl` | Active le support HTTPS pour les appels API (OpenAI, Anthropic, etc.) |

Taille approximative du binaire : 2.4 MB (dépend du nombre de modules importés).

---

## 4. Variantes de backend

### Chronos (`-d:useChronos`)
Remplace `asyncdispatch` / `httpclient` std par la bibliothèque `chronos`.
```bash
nim c -d:useChronos src/Eve.nim
```
Activé dans : `utils/async_compat.nim`, `utils/http_compat.nim`.

### Kyber / Post-Quantique (`-d:useKyber`)
Active la vraie cryptographie post-quantique (Kyber KEM + AES-256-GCM).
```bash
nim c -d:useKyber src/Eve.nim
```
**Dépendances nécessaires** :
- `nim_kyber` — implémentation Nim de ML-KEM
- `nimcrypto` — AES-256-GCM, HMAC, SHA2/SHA3

Modules activés :
- `harness/kyber_crypto.nim` (échange de clés, dérivation AES)
- `harness/cognitive_crypto.nim` (crypto adaptative V1-V5)

> ⚠️ Sans `-d:useKyber`, `harness/kyber_crypto.nim` et `harness/cognitive_crypto.nim` compilent mais leurs corps sont vides/gardés par `when defined(useKyber)`.

---

## 5. Manifeste nimagent.nimble (exemple)

Créer un fichier `nimagent.nimble` à la racine :

```nim
# nimagent.nimble (exemple — à personnaliser)
version       = "0.1.0"
author        = "<nom>"
description   = "SDK Nim pour agents IA compilés — ReAct, mémoire M6, harnais cognitif"
license       = "MIT"
srcDir        = "src"

requires "nim >= 2.0.0"

# Optionnels selon les fonctionnalités activées
# requires "chronos"         # Si -d:useChronos
# requires "nim_kyber"       # Si -d:useKyber
# requires "nimcrypto"       # Si -d:useKyber

# Tâche de vérification syntaxique
task check, "Run nim check on all source files":
  exec "nim check src/nimagent.nim"
  exec "nim check src/Eve.nim"

# Tâche de build
task build_eve, "Build Eve agent in release":
  exec "nim c -d:release -d:ssl src/Eve.nim"
```

---

## 6. Utilisation de `nim check` (CI / pré-commit)

```bash
# Vérifier tous les fichiers .nim (bash loop)
find src -name '*.nim' | while read f; do
  echo "Checking $f..."
  nim check "$f" || exit 1
done
```

**Warnings courants** :
| Warning | Module | Explication |
|---------|--------|-------------|
| `imported but not used: os, base64, uri, tables, sets` | `core/security.nim:1` | Imports dupliqués ou réservés pour extensions futures. |
| `declared but not used: procUnit` | `memory/procedural.nim` | Placeholder dans un module alpha. |
| `declared but not used: triggered` | `memory/prospective.nim` | Placeholder. |
| `declared but not used: spa` / `focused` | `memory/m6_memory.nim` | Variables réservées pour consolidation M6-M16. |

---

## 7. Notes cross-platform

### Linux (développement principal)
- `xdotool` nécessaire pour `computer_control.nim` (clavier, souris, fenêtres)
- `scrot` nécessaire pour `take_screenshot`
- `tesseract` nécessaire pour `scrape_screen_text` (OCR)
- Installation : `sudo apt-get install xdotool scrot tesseract-ocr`

### macOS
- `xdotool` n'existe pas. Équivalent : `cliclick` (disponible via Homebrew).
- L'agent en mode `computer_control` ne fonctionnera pas tel quel sans adapter les appels.

### Windows
- Pas de support natif `computer_control`.
- Nécessite `AutoIt` ou Win32 API via FFI.

> **Portabilité** : compiler `nimagent.nim` sans `computer_control` est portable Linux/macOS/Windows. Ajouter `modVision` ou les tools OS lie l'agent à Linux.

---

## 8. Troubleshooting

### Erreur SSL (appel API HTTPS)
```
Error: unhandled exception: SSL not available
```
→ Recompiler avec `-d:ssl`.

### Erreur binaire manquant (`xdotool`, `scrot`, `tesseract`)
```
sh: 1: xdotool: not found
```
→ Installer les dépendances système (voir §7).

### Compilation trop longue / binaire trop gros
- Le SDK est modulaire. Importer uniquement les modules nécessaires au lieu de `import nimagent`.
- Exemple minimal :
  ```nim
  import agent, providers/ollama, memory/basic_memory, tools/registry
  ```

### `src_svg/` — erreur de compilation depuis le mauvais dossier
Ne jamais compiler depuis `src_svg/` ; il s'agit d'une duplication obsolète de `src/`.
```bash
# ❌ Mauvais
nim c src_svg/Eve.nim

# ✅ Correct
nim c src/Eve.nim
```

### `.ipynb_checkpoints/` — artefacts Jupyter
Jupyter Notebook crée des checkpoints. Les ignorer via `.gitignore` :
```
.ipynb_checkpoints/
```

---

## 9. Points d'entrée (entry points)

| Fichier | Type | Description |
|---------|------|-------------|
| `src/Eve.nim` | Exemple agent | Agent interactif avec LMStudio, outils workspace/horloge/calculatrice |
| `src/nimagent.nim` | Façade SDK | Import/export de tous les modules — pas d'`isMainModule` |
| `src/cognitive_harness/dashboard.nim` | Serveur HTTP | Dashboard basique pour le harnais (stub partiel) |
| `src/cognitive_harness/dashboard_pro.nim` | Serveur HTTP | Dashboard avancé (stub partiel) |
| `src/network/dashboard.nim` | Serveur HTTP | Dashboard alternatif réseau (stub) |

---

## 10. Exemple : compiler un agent custom

Créer `my_agent.nim` :
```nim
import nimagent

let provider = newOllamaProvider(
  baseUrl = "http://localhost:11434",
  model = "llama3.2"
)
let agent = newAgent("MyAgent", provider, config = defaultConfig())

echo await agent.chat("Dis-moi bonjour en Python")
```

Compiler :
```bash
nim c -d:release -d:ssl -o:my_agent my_agent.nim
./my_agent
```

---

## 11. Flags de compilation recommandés par cas d'usage

| Cas d'usage | Commande |
|-------------|----------|
| Agent simple (Ollama local) | `nim c -d:release src/my_agent.nim` |
| Agent appelant API cloud | `nim c -d:release -d:ssl src/my_agent.nim` |
| Agent avec PQ crypto | `nim c -d:release -d:ssl -d:useKyber src/my_agent.nim` |
| Agent avec Chronos | `nim c -d:release -d:useChronos src/my_agent.nim` |
| Vérification rapide (CI) | `nim check src/nimagent.nim && nim check src/Eve.nim` |

---

*Document généré lors de l'audit 2026-05-13.*
