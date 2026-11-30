# Chapter 1 – Introduction à Nim pour les agents LLM

## Pourquoi Nim ?

Nim est un langage de programmation compilé qui combine la ** lisibilité de Python** avec la **performance du C**. Pour construire des agents LLM, ce compromis est précieux : vous écrivez du code concise comme en Python, mais vous produisez un binaire natif léger et rapide.

### Les trois raisons de choisir Nim

| Aspect | Python | Nim | Impact pour un agent LLM |
|---|---|---|---|
| **Vitesse d'exécution** | Interprété | Compilé en C/C++ | Latence divisée par 10–100 |
| **Taille du binaire** | 300 Mo+ avec dépendances | 5–15 Mo seul | Déploiement IoT/edge possible |
| **Mémoire** | GC lourd | ARC/ORC léger | Moins de crashs OOM |
| **Syntaxe** | Lisible | Très proche de Python | Courbe d'apprentissage ~1 jour |
| **Async natif** | `asyncio` externalisé | `async`/`await` intégré | Code plus simple et plus rapide |

### Installation

```bash
# macOS
brew install nim

# Linux (Debian/Ubuntu)
apt-get install nim

# Linux (Arch)
pacman -S nim

# Windows
# Téléchargez l'installateur sur https://nim-lang.org/install.html

# Vérification
nim --version
# Nim Compiler Version 2.0.x
```

### Votre premier programme

```nim
# hello.nim
echo "Hello, Nim !"

# Compilation et exécution
nim c -r hello.nim
```

### Structure d'un projet nimagent

```
mon_projet/
├── src/
│   └── main.nim          # Point d'entrée
├── nimagent_lib.nimble   # Dépendances
├── tests/                # Tests
└── README.md
```

Le fichier `nimagent_lib.nimble` (équivalent du `requirements.txt` ou `package.json`) déclare les dépendances. La bibliothèque `nimagent` elle-même est gérée par `nimble`.

---

## 🔬 Expert Corner – Compilation et options

### Les étapes de compilation

```bash
nim c hello.nim          # Développement (rapide)
nim c -d:release hello.nim    # Production (optimisé)
nim c -d:release --gc:orc hello.nim   # Avec GC avancé
nim c --app:lib hello.nim     # Bibliothèque partagée (.so / .dll)
```

**`-d:release`** active `-O3`, supprime les vérifications de bounds-check et les assertions. Le binaire est 2–10× plus rapide. **Ne jamais l'utiliser pendant le développement** : vous perdriez les messages d'erreur utiles.

### Nim vs C généré

Nim ne compile pas directement en binaire : il génère du **C** (ou C++, Objective-C, JavaScript) que le compilateur C (GCC, Clang, MSVC) transforme en binaire. Cela signifie que :
- Toutes les optimisations du compilateur C profitent à Nim (`-O3`, LTO, PGO).
- Le débogage se fait au niveau Nim (pas besoin de lire le C).
- L'interopérabilité avec C/C++ est native (pas de FFI complexe).

### Idées d'amélioration (non implémentées)

- **Cross-compilation automatique** : Flag `--target:arm64` qui télécharge automatiquement la chaîne de compilation croisée.
- **Hot-reload** : Recompilation partielle pendant le développement, comme `cargo watch` ou `nodemon`.
- **JIT pour les agents** : Compiler les outils dynamiquement générés par le LLM en bytecode pour éviter le temps de compilation C.

---

*Voir aussi : Chapitre 2 (Syntaxe), Chapitre 3 (Types), Chapitre 4 (Macros).*
