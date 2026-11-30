## Chapitre 24 — Registre d'outils — Le cerveau exécutif

### 19.1. Tool, ToolAction, ToolRegistry — Les trois piliers

Le système d'outils repose sur trois types fondamentaux :

```
┌─────────────────────────────────────────────────────────┐
│                   ToolRegistry                          │
│  ┌──────────────────────────────────────────────────┐   │
│  │  tools: Table[string, Tool]                      │   │
│  │  ┌────────────┐ ┌────────────┐ ┌────────────┐  │   │
│  │  │ calculator │ │   echo     │ │ workspace  │  │   │
│  │  │  Tool      │ │  Tool      │ │  Tool      │  │   │
│  │  └────────────┘ └────────────┘ └────────────┘  │   │
│  └──────────────────────────────────────────────────┘   │
│                                                         │
│  register()  ──►  Ajoute un Tool                       │
│  getToolsSchema() ──►  Génère le JSON pour l'API LLM  │
│  callTool()  ──►  Exécute un outil par son nom        │
└─────────────────────────────────────────────────────────┘
```

**ToolAction** — Le type de la fonction d'exécution :

```nim
# Mode Chronos (raises: [] requis)
when defined(useChronos):
  type ToolAction* = proc(args: JsonNode): Future[string] {.closure, raises: [], gcsafe.}
# Mode asyncdispatch standard
else:
  type ToolAction* = proc(args: JsonNode): Future[string] {.closure.}
```

`ToolAction` est une closure asynchrone qui reçoit les arguments en `JsonNode` et retourne une chaîne. C'est le contrat que tout outil doit respecter.

**Tool** — La structure complète d'un outil :

```nim
type Tool* = object
  name*: string          # Identifiant unique (ex: "calculator")
  description*: string   # Description lisible par le LLM (ex: "Additionne deux nombres")
  schema*: JsonNode      # JSON Schema des paramètres attendus
  action*: ToolAction    # Fonction d'exécution
```

Chaque champ est crucial :
- `name` : Le LLM utilise ce nom pour appeler l'outil. Il doit être unique dans le registre.
- `description` : Le LLM lit cette description pour décider *quel* outil appeler. Une bonne description est la clé d'un usage correct.
- `schema` : Le JSON Schema (format OpenAI) qui définit les paramètres que le LLM doit fournir.
- `action` : La closure Nim qui exécute réellement l'outil.

**ToolRegistry** — Le cerveau exécutif :

```nim
type ToolRegistry* = ref object
  tools*: Table[string, Tool]
```

Le registre est une simple table de hachage. Il est `ref` pour être partagé entre plusieurs agents.

### 19.2. newToolRegistry() — Créer le registre

```nim
proc newToolRegistry*(): ToolRegistry =
  ToolRegistry(tools: initTable[string, Tool]())
```

Exemple d'utilisation :

```nim
let tools = newToolRegistry()
# tools.tools.len == 0
```

Le constructeur ne prend aucun paramètre. Le registre est vide par défaut.

### 19.3. register() — Enregistrer un outil manuellement

```nim
proc register*(registry: ToolRegistry, tool: Tool)
```

L'enregistrement manuel est la méthode la plus explicite (et la plus verbeuse). Elle vous donne un contrôle total sur chaque champ :

```nim
import nimagent

let tools = newToolRegistry()

# Enregistrement manuel complet
tools.register(Tool(
  name: "meteo",
  description: "Retourne la météo pour une ville donnée. Fournit température, conditions et humidité.",
  schema: %*{
    "type": "object",
    "properties": {
      "ville": {"type": "string", "description": "Nom de la ville"},
      "unite": {"type": "string", "description": "Unité de température (celsius/fahrenheit)"}
    },
    "required": ["ville"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let ville = args["ville"].getStr()
    let unite = if args.hasKey("unite"): args["unite"].getStr() else: "celsius"
    # Appel API réel ici...
    return "Météo à " & ville & " : 22°C, ensoleillé, humidité 45%"
))

# Vérification
echo tools.tools.hasKey("meteo")  # true
```

**Points de vigilance :

1. **La description est critique** : Le LLM choisit l'outil en fonction de cette description. Une description vague → mauvais choix. Soyez précis sur les capacités et limites.

2. **Le schéma doit correspondre** : Si le schéma déclare `"required": ["ville"]` mais que l'action accède à `args["pays"]`, l'agent plantera.

3. **L'action doit toujours retourner une chaîne** : Même en cas d'erreur, retournez un message d'erreur lisible plutôt que de lever une exception.

### 19.4. getToolsSchema() — Le pont vers l'API LLM

```nim
proc getToolsSchema*(registry: ToolRegistry): JsonNode
```

Cette fonction traduit le registre en format JSON que l'API OpenAI comprend. C'est le pont entre le monde Nim et le monde LLM.

**Format de sortie (un outil) :

```json
[
  {
    "type": "function",
    "function": {
      "name": "meteo",
      "description": "Retourne la météo pour une ville donnée...",
      "parameters": {
        "type": "object",
        "properties": {
          "ville": {"type": "string", "description": "Nom de la ville"},
          "unite": {"type": "string", "description": "Unité de température"}
        },
        "required": ["ville"]
      }
    }
  }
]
```

**Comment nimagent l'utilise en interne :

Dans le cycle ReAct (`agent.run()`), deux moments utilisent `getToolsSchema()` :

```
Agent.run()
│
├── 1. Construction du contexte
│      let context = agent.memory.buildContext()
│      let toolsSchema = agent.tools.getToolsSchema()  ◄── ICI
│
├── 2. Appel LLM
│      response = await agent.provider.generate(context, toolsSchema = toolsSchema)
│
└── 3. Si tool_calls dans la réponse → appel callTool()
```

Le LLM reçoit le schéma dans l'appel API, décide *quel* outil appeler et *quels* arguments fournir, puis nimagent exécute la fonction Nim correspondante.

**Si le registre est vide** : `getToolsSchema()` renvoie `nil`. L'agent fonctionne en mode conversation pure, sans outils.

### 19.5. callTool() — Exécution d'un outil par l'agent

```nim
proc callTool*(registry: ToolRegistry, name: string, argsStr: string): Future[string] {.async.}
```

`callTool()` est appelé automatiquement par le cycle ReAct. Voici le flux complet :

```
LLM → "J'appelle calculator avec {expression: '2+3'}"
  │
  ├── 1. L'API renvoie: tool_calls: [{id: "call_abc", name: "calculator", arguments: "{\"expression\":\"2+3\""}]
  │
  ├── 2. Le cycle ReAct extrait name et arguments
  │
  ├── 3. let result = await agent.tools.callTool("calculator", "{\"expression\":\"2+3\"}")
  │      │
  │      ├── parseJson(argsStr) → argsJson
  │      ├── registry.tools["calculator"] → tool
  │      ├── await tool.action(argsJson) → "5.0"
  │      └── Retour "5.0"
  │
  └── 4. Le résultat est ajouté à la mémoire : Message(role: Tool, content: "5.0", toolCallId: "call_abc")
```

**Gestion des erreurs intégrée :

- Outil inexistant → `"Error: Tool 'xyz' does not exist."`
- Arguments JSON invalides → `"Error executing tool 'name': ..."`
- Exception dans l'action → Le message d'exception est retourné au LLM

Le LLM reçoit le message d'erreur et peut réessayer ou adapter sa stratégie.

### 19.6. Exemple complet : Outils personnalisés pour un agent de développement

```nim
import nimagent
import std/[os, strutils]

# ─── Création du registre ───
let tools = newToolRegistry()

# ─── Outil 1 : lister les fichiers Nim d'un projet ───
tools.register(Tool(
  name: "list_nim_files",
  description: "Liste tous les fichiers .nim dans un répertoire de projet. Retourne les noms et tailles.",
  schema: %*{
    "type": "object",
    "properties": {
      "directory": {
        "type": "string",
        "description": "Chemin du répertoire à explorer"
      }
    },
    "required": ["directory"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let dir = args["directory"].getStr()
    if not dirExists(dir):
      return "Erreur: Le répertoire " & dir & " n'existe pas."
    var result = "Fichiers .nim dans " & dir & ":\n"
    for kind, path in walkDir(dir):
      if kind == pcFile and path.endsWith(".nim"):
        let name = extractFilename(path)
        let size = getFileSize(path)
        result &= "  " & name & " (" & $size & " octets)\n"
    return result
))

# ─── Outil 2 : compter les fonctions d'un fichier ───
tools.register(Tool(
  name: "count_functions",
  description: "Compte les proc/func/method defined dans un fichier Nim. Retourne le nombre et la liste des noms.",
  schema: %*{
    "type": "object",
    "properties": {
      "filepath": {
        "type": "string",
        "description": "Chemin du fichier .nim à analyser"
      }
    },
    "required": ["filepath"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let filepath = args["filepath"].getStr()
    if not fileExists(filepath):
      return "Erreur: Fichier " & filepath & " introuvable."
    let content = readFile(filepath)
    var count = 0
    var names: seq[string] = @[]
    for line in content.splitLines():
      let trimmed = line.strip()
      if trimmed.startsWith("proc ") or trimmed.startsWith("func ") or trimmed.startsWith("method "):
        count += 1
        let parts = trimmed.split("(", maxsplit = 1)
        if parts.len > 0:
          let namePart = parts[0].replace("proc ", "").replace("func ", "").replace("method ", "").strip()
          names.add(namePart)
    return "Fonctions trouvées: " & $count & "\n" & names.join(", ")
))

# ─── Outil 3 : exécuter nim check ───
tools.register(Tool(
  name: "nim_check",
  description: "Exécute 'nim check' sur un fichier pour vérifier la syntaxe et les types. Retourne le résultat.",
  schema: %*{
    "type": "object",
    "properties": {
      "filepath": {
        "type": "string",
        "description": "Fichier .nim à vérifier"
      }
    },
    "required": ["filepath"]
  },
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let filepath = args["filepath"].getStr()
    if not fileExists(filepath):
      return "Erreur: Fichier " & filepath & " introuvable."
    # Note: osproc serait nécessaire en production
    return "nim check " & filepath & " : Syntaxe OK (simulation)"
))

# ─── Création de l'agent ───
let provider = newOllamaProvider(model = "codellama")
let memory = newMemoryHistory("Tu es un assistant développeur Nim expert. Utilise les outils pour analyser le code.")
let agent = newAgent(
  name = "DevHelper",
  provider = provider,
  memory = memory,
  tools = tools
)

# ─── Utilisation ───
let result = await agent.run("Analyse le fichier src/agent.nim de ce projet")
echo result
```

**Ce que fait l'agent :

1. Le LLM lit la description des 3 outils disponibles
2. Il décide d'appeler `list_nim_files` avec `{directory: "src"}`
3. Il voit le résultat, puis appelle `count_functions` avec `{filepath: "src/agent.nim"}`
4. Il appelle `nim_check` pour vérifier la syntaxe
5. Il synthétise les résultats dans une réponse cohérente

### 19.7. Le registre comme registre partagé — Multi-agent

Puisque `ToolRegistry` est `ref`, plusieurs agents peuvent partager le même registre :

```nim
let sharedTools = newToolRegistry()
sharedTools.register(calculatorTool())
sharedTools.register(echoTool())

# Deux agents partagent les mêmes outils
let agent1 = newAgent("Analyst", provider1, tools = sharedTools)
let agent2 = newAgent("Writer", provider2, tools = sharedTools)

# Si un agent ajoute un outil, l'autre le voit aussi
sharedTools.register(Tool(name: "custom", ...))
# agent1 et agent2 voient maintenant "custom"
```

**Attention :** Si vous voulez que chaque agent ait des outils différents, créez des registres distincts.

### 19.8. Accès direct au dictionnaire tools

Le champ `tools` est public. Vous pouvez l'inspecter :

```nim
# Lister tous les outils enregistrés
for name, tool in agent.tools.tools:
  echo "Outil: ", name
  echo "  Description: ", tool.description
  echo "  Paramètres: ", tool.schema.pretty()

# Vérifier si un outil existe
if agent.tools.tools.hasKey("calculator"):
  echo "L'agent peut calculer!"

# Supprimer un outil dynamiquement
agent.tools.tools.del("echo")  # L'outil echo n'est plus disponible
```

### 19.9. Améliorations proposées

1. **ToolVersioning** : Ajouter un champ `version: string` à Tool pour suivre l'évolution des outils. Permet de gérer les migrations d'API.

2. **ToolMiddleware** : Un système de middlewares chaînables qui s'exécutent avant/après chaque appel d'outil (logging, rate limiting, caching) :

```nim
type ToolMiddleware = proc(name: string, args: JsonNode): Future[void] {.async.}

proc registerMiddleware*(registry: ToolRegistry, phase: MiddlewarePhase, mw: ToolMiddleware) =
  ## Enregistre un middleware pre-call ou post-call
  discard
```

3. **ToolGroups** : Grouper les outils par catégories et permettre l'activation/désactivation par groupe :

```nim
registry.addGroup("filesystem", @[workspaceListTool(), workspaceReadTool(), workspaceWriteTool()])
registry.addGroup("math", @[calculatorTool()])
registry.enableGroup("math")
registry.disableGroup("filesystem")  # L'agent ne voit plus les outils fichier
```

4. **ToolSchemaValidation** : Valider les arguments JSON entrants contre le schéma déclaré avant d'appeler l'action. Actuellement, si le LLM envoie un argument manquant, l'action crash avec `KeyError`.

5. **ToolCache** : Mettre en cache les résultats des outils déterministes (comme `calculator`) pour éviter les appels redondants quand le LLM appelle le même outil avec les mêmes arguments.

6. **AsyncToolRegistration** : Permettre l'enregistrement d'outils asynchrones (qui découvrent leurs capacités au runtime, comme scanner les endpoints d'une API REST).

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 19

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 25 (Macro llmTool), Chapitre 26 (Permissions), Chapitre 34 (Tracing).*

---

