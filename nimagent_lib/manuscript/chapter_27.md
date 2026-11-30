## Chapitre 27 — Outils intégrés — Calculator, Echo, Time, Workspace

Les outils intégrés (`builtin`) sont des outils prêts à l'emploi, créés avec le macro `llmTool`. Ils servent à la fois d'outils fonctionnels et de modèles pour vos propres créations.

### 22.1. Calculator — Arithmétique sécurisée

**Module** : `tools/builtin/calculator.nim`
**Fonction générée** : `calculatorTool()`

```nim
llmTool "Perform basic arithmetic calculations safely. Supports addition (+), subtraction (-), multiplication (*), and division (/). Returns the numerical result as a string.":
  proc calculator(expression: string): Future[string] {.async.} =
```

**Fonctionnement interne :

La calculatrice n'utilise PAS `eval()` — elle implémente un parseur manuel pour des raisons de sécurité :

1. **Validation des caractères** : Seuls `0-9`, `+`, `-`, `*`, `/`, `.`, ` `, `(`, `)`, `^` sont autorisés
2. **Parsing séquentiel** : Les nombres sont extraits dans une séquence, les opérateurs dans une autre
3. **Calcul gauche-à-droite** : Résultat = numbers[0], puis application de chaque opérateur
4. **Division par zéro** : Retourne `"Error: Division by zero"` au lieu de crasher

**Exemple d'usage par l'agent :

```nim
let tools = newToolRegistry()
tools.register(calculatorTool())

# L'agent peut maintenant calculer :
# User: "Combien font 15% de 234 ?"
# LLM: appelle calculator({expression: "234 * 0.15"})
# Résultat: "35.1"
# LLM répond: "15% de 234 font 35.1"
```

**Limites connues :

- Pas de priorité des opérateurs : `2+3*4` = 20 (gauche-à-droite) au lieu de 14 (priorité *)
- Pas de fonctions mathématiques (sin, cos, sqrt)
- Les parenthèses sont acceptées en validation mais pas interprétées

**Contournement des priorités :

Si vous avez besoin des priorités mathématiques, utilisez l'opérateur `^` pour la puissance et reformulez. Pour un vrai calculator avec priorité, voyez les améliorations proposées.

### 22.2. Echo — Debug et test roundtrip

**Module** : `tools/builtin/echo.nim`
**Fonctions générées** : `echoMessageTool()`

```nim
llmTool "Echo tool for debugging. Returns the input arguments as a formatted string. Useful for testing the tool-calling roundtrip without side effects.":
  proc echoMessage(message: string): Future[string] {.async.} =
    return "Echo: " & message
```

L'outil echo est un outil de **diagnostic**. Il vous permet de vérifier que :

1. L'agent appelle bien des outils (et pas seulement parle)
2. Le formatage des arguments est correct
3. Le roundtrip LLM → callTool → réponse fonctionne

**Usage de test :

```nim
let tools = newToolRegistry()
tools.register(echoMessageTool())

# Si l'agent dit "Appelle echo avec bonjour" et reçoit "Echo: bonjour",
# tout le pipeline est fonctionnel.
```

**Fonction constructeur alternative :

Le module echo expose aussi `echoTool()` qui crée un `Tool` sans utiliser le macro — montrant l'approche manuelle :

```nim
proc echoTool*(): Tool =
  Tool(
    name: "echo",
    description: "Echo for testing",
    schema: %*{
      "type": "object",
      "properties": {"message": {"type": "string"}},
      "required": ["message"]
    },
    action: proc(args: JsonNode): Future[string] {.async, closure.} =
      return "Echo: " & args["message"].getStr()
  )
```

### 22.3. Time — Horodatage multi-format

**Module** : `tools/builtin/time.nim`
**Fonction générée** : `timeNowTool()`

```nim
llmTool "Time tool for timestamps. Useful for logs, reports, timestamps":
  proc timeNow(format: string = "iso8601"): Future[string] {.async.} =
```

**Formats supportés :

| Format | Description | Exemple de sortie |
|--------|-------------|-------------------|
| `iso8601` | Norme ISO 8601 | `2024-12-15T14:30:00+01:00` |
| `rfc2822` | Format email/RFC 2822 | `Sun, 15 Dec 2024 14:30:00 +0100` |
| `unix` | Timestamp Unix (secondes) | `1702645800` |
| `date` | Date uniquement | `2024-12-15` |
| `time` | Heure uniquement | `14:30:00` |

**Exemple :

```nim
tools.register(timeNowTool())

# L'agent peut répondre à :
# User: "Quelle heure est-il ?"
# LLM: appelle timeNow({format: "iso8601"})
# Résultat: "2024-12-15T14:30:00+01:00"
```

### 22.4. Workspace — Opérations fichier sandboxées

**Module** : `tools/builtin/workspace.nim`
**Fonctions générées** : `workspaceListTool()`, `workspaceReadTool()`, `workspaceWriteTool()`

Le workspace est un **bac à sable sécurisé** pour les opérations fichier. L'agent ne peut lire/écrire que dans un répertoire `workspace/` spécifique.

#### WorkspaceConfig — Configuration de sécurité

```nim
type WorkspaceConfig* = object
  root*: string           # Répertoire racine (ex: /home/user/workspace)
  maxReadBytes*: int      # Taille max de lecture (default: 1MB)
  maxWriteBytes*: int     # Taille max d'écriture (default: 1MB)
  allowOverwrite*: bool   # Autoriser l'écrasement (default: false)
  allowHidden*: bool      # Autoriser les fichiers cachés (default: false)
  maxDepth*: int          # Profondeur max d'exploration (default: 3)
  maxFiles*: int          # Nombre max de fichiers listés (default: 100)
```

#### validateWorkspacePath() — Le gardien

```nim
proc validateWorkspacePath*(config: WorkspaceConfig, path: string): tuple[isValid: bool, error: string]
```

Cette fonction applique **5 règles de sécurité** :

```
┌─────────────────────────────────────────────────────┐
│           validateWorkspacePath()                    │
│                                                     │
│  1. Chemins absolus ? ──► REJET                     │
│     "/etc/passwd" → ❌                               │
│                                                     │
│  2. Traversée ".." ? ──► REJET                      │
│     "../../secret" → ❌                              │
│                                                     │
│  3. Fichiers cachés ? ──► REJET (sauf allowHidden)  │
│     ".env" → ❌                                     │
│                                                     │
│  4. Échappement du root ? ──► REJET                 │
│     "subdir/../../.." → ❌ (après résolution)       │
│                                                     │
│  5. Dans le workspace ? ──► OK ✅                  │
│     "src/main.nim" → ✅                             │
└─────────────────────────────────────────────────────┘
```

#### workspaceList — Lister les fichiers

```nim
llmTool "List files in the workspace directory...":
  proc workspaceList(path: string = ".", includeHidden: bool = false): Future[string] {.async.} =
```

Retourne un tableau JSON avec nom, type (file/directory), taille et date de modification.

**Exemple de sortie :

```json
[
  {"name": "main.nim", "type": "file", "size": 2048, "modified": "2024-12-15 10:30:00"},
  {"name": "config", "type": "directory", "size": 0, "modified": ""}
]
```

#### workspaceRead — Lire un fichier

```nim
llmTool "Read a file from the workspace...":
  proc workspaceRead(path: string, maxBytes: int = 1048576): Future[string] {.async.} =
```

- `maxBytes` : Plafond de lecture (capped à 1MB même si le LLM demande plus)
- Les fichiers cachés sont rejetés par défaut
- Les fichiers trop grands sont signalés

#### workspaceWrite — Écrire dans un fichier

```nim
llmTool "Write content to a file in the workspace...":
  proc workspaceWrite(path: string, content: string, allowOverwrite: bool = false): Future[string] {.async.} =
```

- L'écrasement est **désactivé par défaut** — l'agent doit explicitement demander `allowOverwrite: true`
- Le contenu est plafonné à 1MB
- Les répertoires parents sont créés automatiquement si nécessaires

**Exemple d'agent avec workspace :

```nim
let tools = newToolRegistry()
tools.register(workspaceListTool())
tools.register(workspaceReadTool())
tools.register(workspaceWriteTool())

let agent = newAgent(
  name = "CodeWriter",
  provider = newOllamaProvider(model = "codellama"),
  tools = tools,
  config = AgentConfig(maxSteps: 30)
)

# L'agent peut :
# 1. Lister les fichiers du workspace
# 2. Lire le contenu d'un fichier existant
# 3. Créer de nouveaux fichiers
# Mais NE PEUT PAS :
# - Accéder à des fichiers en dehors du workspace
# - Écraser un fichier existant (sauf allowOverwrite=true)
# - Lire des fichiers cachés (.env, .git, etc.)
```

### 22.5. Ajouter vos propres outils intégrés

Le module `builtin.nim` est un simple module d'exportation :

```nim
import ./builtin/[echo, calculator, time, workspace]
export echo, calculator, time, workspace
```

Pour ajouter vos propres outils intégrés :

1. Créez un fichier `tools/builtin/my_tool.nim`
2. Utilisez `llmTool` pour définir l'outil
3. Ajoutez l'import dans `tools/builtin.nim`

**Exemple — Outil de traduction intégré :

```nim
# tools/builtin/translator.nim
import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/strutils

llmTool "Traduit un texte entre différentes langues en utilisant le LLM lui-même":
  proc translateText(text: string, sourceLang: string = "français", targetLang: string = "anglais"): Future[string] {.async.} =
    # Cet outil utilise l'agent lui-même pour traduire
    return "Traduction demandée: " & text & " de " & sourceLang & " vers " & targetLang
```

Puis dans `builtin.nim` :

```nim
import ./builtin/[echo, calculator, time, workspace, translator]
export echo, calculator, time, workspace, translator
```

### 22.6. Améliorations proposées

1. **Calculator avec priorité** : Remplacer le parseur gauche-à-droite par un parseur shunting-yard (Edsger Dijkstra) qui respecte les priorités mathématiques :

```nim
# Au lieu de: 2+3*4 = 20 (actuel)
# Avoir: 2+3*4 = 14 (correct)
```

2. **Workspace avec versionnement** : Chaque écriture crée une version (git-like) avec rollback possible. L'agent peut revenir en arrière.

3. **WebFetch builtin** : Un outil intégré pour récupérer des pages web, avec validation de domaine et limite de taille.

4. **Shell builtin sécurisé** : Un outil qui exécute des commandes shell dans un conteneurisolé, avec liste blanche de commandes autorisées.

5. **DatabaseQuery builtin** : Un outil pour interroger des bases de données SQLite avec des requêtes en lecture seule.

6. **ImageAnalysis builtin** : Pour les modèles avec vision, un outil qui encode une image en base64 et la joint dans le contexte.

---


---

# Partie VI — Swarm & Multi-Agent

Un agent est puissant. Un essaim d'agents est un phénomène émergent. Cette partie couvre l'architecture multi-agent de nimagent : le bus d'événements qui relie les agents, l'acteur qui les encapsule, l'humain dans la boucle, le nœud distribué (NOUVEAU), et des patterns de swarm originaux et stimulants.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 22

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 28 (EventBus), Chapitre 29 (SwarmActor), Chapitre 31 (SwarmNode).*
