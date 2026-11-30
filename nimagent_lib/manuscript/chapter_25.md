## Chapitre 25 — Le macro llmTool — Magie de la génération

### 20.1. Comment le macro fonctionne — De la proc Nim à l'outil LLM

Le macro `llmTool` est le cœur de la productivité de nimagent. Il transforme une procédure Nim ordinaire en un outil LLM complet, en générant automatiquement le JSON Schema et la closure d'exécution.

**Sans llmTool (manuel, verbeux) :

```nim
# 1. Écrire la proc
proc calculator(expression: string): Future[string] {.async.} =
  # ... logique ...

# 2. Écrire le schéma JSON à la main
let schema = %*{
  "type": "object",
  "properties": {
    "expression": {"type": "string"}
  },
  "required": ["expression"]
}

# 3. Créer la closure
let tool = Tool(
  name: "calculator",
  description: "Additionne, soustrait...",
  schema: schema,
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    let expression = args["expression"].getStr()
    return await calculator(expression)
)

# 4. Enregistrer
tools.register(tool)
```

**Avec llmTool (automatique, 3 lignes) :

```nim
llmTool "Additionne, soustrait, multiplie et divise":
  proc calculator(expression: string): Future[string] {.async.} =
    # ... logique ...

# Plus tard :
tools.register(calculatorTool())  # Le macro a généré calculatorTool()
```

### 20.2. Anatomie de l'expansion macro

Quand vous écrivez `llmTool "description": proc foo(x: int): ...`, le macro génère :

**Étape 1** — La procédure originale est conservée inchangée :
```nim
proc calculator(expression: string): Future[string] {.async.} =
  # ... votre code ...
```

**Étape 2** — Une fonction `xxxTool()` est générée :
```nim
proc calculatorTool*(): Tool =
  # Construction du JSON Schema
  var props = newJObject()
  props["expression"] = %*{"type": "string"}

  var schema = newJObject()
  schema["type"] = %"object"
  schema["properties"] = props
  schema["required"] = %["expression"]

  # Construction de la closure d'action
  Tool(
    name: "calculator",
    description: "Additionne, soustrait, multiplie et divise",
    schema: schema,
    action: proc(argsJson: JsonNode): Future[string] {.async, closure.} =
      let expression = argsJson["expression"].getStr()
      return $(await calculator(expression))
  )
```

**Ce que le macro fait automatiquement :

| Tâche | Manuel | llmTool |
|-------|--------|---------|
| Nom de l'outil | À écrire | Déduit du nom de la proc |
| Description | À écrire | Pris du 1er paramètre string |
| JSON Schema | À construire | Généré depuis les types Nim |
| Extraction des args | À coder | Généré: `argsJson["x"].getInt()` |
| Paramètres requis | À lister | Déduit des paramètres sans défaut |
| Paramètres optionnels | À coder `hasKey` | Généré avec valeur par défaut |
| Appel de la proc | À câbler | Généré automatiquement |

### 20.3. Types supportés et leur mapping JSON

Le macro supporte 4 types Nim de base avec leur mapping JSON Schema :

| Type Nim | Type JSON Schema | Méthode d'extraction |
|----------|----------------|---------------------|
| `int` | `"integer"` | `getInt()` |
| `float`, `float64`, `float32` | `"number"` | `getFloat()` |
| `bool` | `"boolean"` | `getBool()` |
| `string` | `"string"` | `getStr()` |

**Exemple avec tous les types :

```nim
llmTool "Crée un profil utilisateur avec tous les types de données":
  proc createProfile(name: string, age: int, score: float, active: bool): Future[string] {.async.} =
    return "Profil: " & name & ", " & $age & " ans, score=" & $score & ", actif=" & $active

# Le schéma généré :
# {
#   "type": "object",
#   "properties": {
#     "name": {"type": "string"},
#     "age": {"type": "integer"},
#     "score": {"type": "number"},
#     "active": {"type": "boolean"}
#   },
#   "required": ["name", "age", "score", "active"]
# }
```

### 20.4. Paramètres optionnels — Valeurs par défaut

Un paramètre avec valeur par défaut devient optionnel dans le schéma (pas dans `"required"`) :

```nim
llmTool "Recherche des documents avec filtres optionnels":
  proc search(query: string, maxResults: int = 10, includeHidden: bool = false): Future[string] {.async.} =
    var results = "Recherche '" & query & "' (max=" & $maxResults
    if includeHidden:
      results &= ", y compris cachés"
    results &= ")"
    return results

# Schéma généré :
# {
#   "type": "object",
#   "properties": {
#     "query": {"type": "string"},
#     "maxResults": {"type": "integer"},
#     "includeHidden": {"type": "boolean"}
#   },
#   "required": ["query"]               ◄── SEUL query est requis !
# }
```

**Code d'extraction généré pour les optionnels :

```nim
# Pour maxResults: int = 10
let maxResults = if argsJson.hasKey("maxResults"): argsJson["maxResults"].getInt() else: 10

# Pour includeHidden: bool = false
let includeHidden = if argsJson.hasKey("includeHidden"): argsJson["includeHidden"].getBool() else: false
```

Le LLM peut omettre ces paramètres — les valeurs par défaut seront utilisées.

### 20.5. Exemples avancés

#### Outil avec logique métier complexe

```nim
llmTool "Vérifie si un mot de passe respecte les règles de sécurité (8+ chars, majuscule, chiffre, spécial)":
  proc checkPassword(password: string): Future[string] {.async.} =
    var issues: seq[string] = @[]
    if password.len < 8:
      issues.add("Moins de 8 caractères")
    if not password.any(isUpperAscii):
      issues.add("Pas de majuscule")
    var hasDigit = false
    for c in password:
      if c in {'0'..'9'}: hasDigit = true
    if not hasDigit:
      issues.add("Pas de chiffre")
    var hasSpecial = false
    for c in password:
      if c in {'!', '@', '#', '$', '%', '&', '*'}: hasSpecial = true
    if not hasSpecial:
      issues.add("Pas de caractère spécial")
    if issues.len == 0:
      return "✅ Mot de passe robuste !"
    return "❌ Problèmes: " & issues.join(", ")
```

#### Outil avec paramètres entiers et flottants

```nim
llmTool "Calcule l'aire d'un rectangle et optionnellement le périmètre":
  proc rectangleArea(width: float, height: float, includePerimeter: bool = false): Future[string] {.async.} =
    let area = width * height
    var result = "Aire: " & $area
    if includePerimeter:
      let perim = 2.0 * (width + height)
      result &= ", Périmètre: " & $perim
    return result
```

#### Outil pour la manipulation de chaînes

```nim
llmTool "Convertit un texte entre différents encodages (base64, hex, rot13)":
  proc convertText(text: string, encoding: string = "base64"): Future[string] {.async.} =
    case encoding.toLowerAscii():
    of "base64":
      import std/base64
      return encode(text)
    of "hex":
      var hex: string
      for c in text:
        hex &= c.int.toHex(2)
      return hex
    of "rot13":
      var result: string
      for c in text:
        if c in {'a'..'m'} or c in {'A'..'M'}:
          result &= chr(c.int + 13)
        elif c in {'n'..'z'} or c in {'N'..'Z'}:
          result &= chr(c.int - 13)
        else:
          result &= c
      return result
    else:
      return "Encodage non supporté: " & encoding & ". Utilisez base64, hex ou rot13."
```

### 20.6. Enregistrement multiple — Créer un kit d'outils

Le macro génère une fonction `xxxTool()` pour chaque proc. Vous pouvez toutes les enregistrer en une fois :

```nim
import nimagent/tools/builtin

let tools = newToolRegistry()
tools.register(calculatorTool())     # Généré par llmTool dans calculator.nim
tools.register(echoMessageTool())    # Généré par llmTool dans echo.nim
tools.register(timeNowTool())        # Généré par llmTool dans time.nim
tools.register(workspaceListTool())  # Généré par llmTool dans workspace.nim
tools.register(workspaceReadTool())
tools.register(workspaceWriteTool())
```

Ou plus simplement avec le module `builtin` :

```nim
import nimagent/tools/builtin
let tools = newToolRegistry()
# Tous les outils intégrés sont disponibles via leurs fonctions Tool()
```

### 20.7. Limites actuelles et contournements

**Limite 1 — Types composés non supportés

Le macro ne supporte pas les `seq[string]`, `Table`, `enum` ou types personnalisés.

*Contournement* : Utilisez `string` et parsez manuellement dans l'action :

```nim
llmTool "Recherche avec tags multiples (séparés par virgule)":
  proc searchByTags(tags: string): Future[string] {.async.} =
    let tagList = tags.split(",").mapIt(it.strip())
    # tagList est seq[string] maintenant
    return "Tags: " & tagList.join(", ")
```

**Limite 2 — Les descriptions de paramètres ne sont pas générées

Le schéma JSON produit `{ "type": "string" }` sans le champ `"description"` optionnel.

*Contournement* : Modifiez le Tool après génération :

```nim
let tool = calculatorTool()
# Ajouter des descriptions de paramètres au schéma
tool.schema["properties"]["expression"]["description"] = %"Expression arithmétique simple (+, -, *, /)"
tools.register(tool)
```

**Limite 3 — Pas de retour synchrone

Le macro attend `'async` ou génère `return $(procName(...))` qui convertit tout en chaîne.

*Contournement* : Pour les procs synchrones, le macro ajoute quand même `await` si la proc retourne un `Future`.

**Limite 4 — L'outil généré n'inclut pas les permissions

Le type `Tool` n'a pas de champ permissions (celles-ci sont gérées séparément).

*Contournement* : Ajoutez un wrapper ;

```nim
let tool = myCustomTool()
# La gestion des permissions se fait au niveau des hooks, pas de l'outil
```

### 20.8. Le mécanisme interne du macro — Pour les curieux

Si vous voulez écrire vos propres macros ou étendre `llmTool`, voici le fonctionnement interne en pseudo-code :

```
1. Parse le nœud AST de la procédure
2. Extrait le nom (→ nom de l'outil)
3. Pour chaque paramètre :
   a. Lit le type (int→"integer", float→"number", etc.)
   b. Vérifie s'il a une valeur par défaut
   c. Si pas de défaut → ajoute à "required"
   d. Génère le code d'extraction: argsJson["paramName"].getXxx()
4. Construit le nœud AST du JSON Schema
5. Construit le nœud AST de la closure action
6. Génère la proc xxxTool() qui retourne le Tool complet
7. Retourne l'AST combiné (proc originale + proc Tool)
```

La clé du macro est le **quote do** de Nim, qui permet de générer du code Nim à partir de patrons (templates) en y injectant des variables calculées au compile-time.

### 20.9. Améliorations proposées

1. **Support des types composés** : `seq[string]` → `{"type": "array", "items": {"type": "string"}}`, `Table[string, int]` → `{"type": "object", "additionalProperties": {"type": "integer"}}`.

2. **Descriptions de paramètres** : Permettre des annotations dans les commentaires Nim :

```nim
llmTool "Recherche de documents":
  proc search(
    query: string,        ## La requête de recherche en langage naturel
    maxResults: int = 10  ## Nombre maximum de résultats
  ): Future[string] {.async.} =
    discard
```

3. **Support des enums** : Mapper automatiquement les enums Nim en `"enum"` JSON Schema :

```nim
type OutputFormat = enum mdFormat, htmlFormat, jsonFormat
llmTool "Exporte au format choisi":
  proc exportData(format: OutputFormat): Future[string] {.async.} =
    discard
# → {"type": "string", "enum": ["mdFormat", "htmlFormat", "jsonFormat"]}
```

4. **Outil conditionnel** : Permettre d'activer/désactiver un outil selon le contexte :

```nim
llmTool "delete_file", enabled = false:
  proc deleteFile(path: string): Future[string] {.async.} =
    discard
```

5. **Schema de retour** : Documenter non seulement les paramètres d'entrée mais aussi le format de sortie, pour que le LLM puisse mieux interpréter les résultats.

6. **Validation automatique** : Le macro devrait injecter un code de validation qui vérifie les types et la présence des arguments requis avant d'appeler la procédure, retournant un message d'erreur clair au LLM au lieu d'un crash.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 20

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 24 (Registre), Chapitre 26 (Permissions).*
