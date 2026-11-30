## Chapitre 12 — Le cycle de vie complet d'un agent

### 7.1. Création → Configuration → Exécution → Persistance

Le cycle de vie complet d'un agent suit 4 phases :

```
CRÉATION ──► CONFIGURATION ──► EXÉCUTION ──► PERSISTANCE
   │              │                │               │
   │              │                │               ├── saveToDisk()
   │              │                │               ├── loadFromDisk()
   │              │                │               └── Réutilisation
   │              │                │
   │              │                ├── run() / chat()
   │              │                ├── Appels outils
   │              │                └── Hooks
   │              │
   │              ├── setSystemPrompt()
   │              ├── AgentConfig
   │              ├── register(tools)
   │              └── hooks
   │
   ├── newAgent()
   ├── newXxxProvider()
   └── newMemoryHistory()
```

### 7.2. Sauvegarde et rechargement d'un agent

L'état d'un agent est contenu dans sa `MemoryHistory`. La sauvegarde et le rechargement se font via `saveToDisk()` et `loadFromDisk()` :

```nim
# Sauvegarder
agent.memory.saveToDisk("session_2024_05_03.json")

# Recharger (dans un nouveau run)
let loadedMemory = loadFromDisk("session_2024_05_03.json")
let agent2 = newAgent("Suite", provider, memory = loadedMemory)

# L'agent continue la conversation
let reponse = await agent2.run("Qu'avions-nous dit la dernière fois ?")
```

**Format du fichier de sauvegarde :
```json
{
  "systemPrompt": "Tu es un assistant utile.",
  "messages": [
    {"role": 1, "content": "Bonjour !"},
    {"role": 2, "content": "Bonjour ! Comment puis-je vous aider ?"}
  ]
}
```

### 7.3. Agent multi-sessions

Pour gérer plusieurs sessions de conversation avec le même agent :

```nim
import nimagent
import std/times

type Session = object
  id: string
  timestamp: string
  memory: MemoryHistory

proc saveSession(agent: Agent, sessionId: string) =
  let filename = "sessions/" & sessionId & ".json"
  agent.memory.saveToDisk(filename)

proc loadSession(provider: LLMProvider, sessionId: string): Agent =
  let filename = "sessions/" & sessionId & ".json"
  let mem = if fileExists(filename): loadFromDisk(filename)
            else: newMemoryHistory()
  return newAgent(sessionId, provider, memory = mem)

# Usage
let provider = newOllamaProvider()
let agent = loadSession(provider, "user_42")
await agent.run("Bonjour !")
saveSession(agent, "user_42")
```

### 7.4. Exemple : Agent avec mémoire persistante et compétences

Cet exemple combine tous les concepts : agent complet, mémoire persistante, outils personnalisés, compétences, hooks de sécurité.

```nim
import nimagent

proc main() {.async.} =
  # ── 1. Configuration ──
  let provider = newOllamaProvider(model = "llama3.2")

  # ── 2. Outils personnalisés ──
  let tools = newToolRegistry()

  tools.register(Tool(
    name: "read_file",
    description: "Lit le contenu d'un fichier texte",
    schema: %*{
      "type": "object",
      "properties": {
        "path": {"type": "string", "description": "Chemin du fichier"}
      },
      "required": ["path"]
    },
    action: proc(args: JsonNode): Future[string] {.async, closure.} =
      try:
        return readFile(args["path"].getStr())
      except:
        return "Erreur: fichier introuvable"
  ))

  tools.register(Tool(
    name: "list_files",
    description: "Liste les fichiers d'un répertoire",
    schema: %*{
      "type": "object",
      "properties": {
        "dir": {"type": "string", "description": "Répertoire à lister"}
      },
      "required": ["dir"]
    },
    action: proc(args: JsonNode): Future[string] {.async, closure.} =
      try:
        var files = ""
        for kind, path in walkDir(args["dir"].getStr()):
          files &= path & "\n"
        return if files.len > 0: files else: "Répertoire vide"
      except:
        return "Erreur: répertoire introuvable"
  ))

  # ── 3. Compétences ──
  let skills = newSkillManager("skills")
  # Les fichiers .md dans skills/ seront injectés dans le contexte

  # ── 4. Hooks de sécurité ──
  let hooks = RuntimeHooks(
    beforeToolCall: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool] {.async.} =
      # Bloquer la lecture de fichiers sensibles
      if toolName == "read_file":
        let path = args["path"].getStr()
        if path.contains("/etc/passwd") or path.contains(".env"):
          traceError(agent.name, "Accès refusé: " & path)
          return false
      return true
    ,

    onCycleEnd: proc(agent: Agent, step: int, response: string): Future[void] {.async.} =
      # Auto-sauvegarde tous les 5 cycles
      if step mod 5 == 0 and response.len > 0:
        agent.memory.saveToDisk("auto_save.json")
        traceInfo(agent.name, "Auto-sauvegarde effectuée")
  )

  # ── 5. Création de l'agent ──
  let mem = if fileExists("conversation.json"):
             loadFromDisk("conversation.json")
           else:
             newMemoryHistory()

  let agent = newAgent(
    name = "AgentFichier",
    provider = provider,
    memory = mem,
    tools = tools,
    config = AgentConfig(
      maxSteps: 50,
      maxContextTokens: 0,
      enableTracing: true,
      compactEvery: 10,
      systemPrompt: "Tu es un assistant qui aide à explorer des fichiers. " &
                    "Tu peux lire des fichiers et lister des répertoires."
    ),
    hooks = hooks,
    skills = skills
  )

  # ── 6. Boucle interactive ──
  echo "=== Agent Fichier (tapez /quit pour sauvegarder et quitter) ==="
  while true:
    stdout.write("\nVous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    if input == "/quit":
      agent.memory.saveToDisk("conversation.json")
      echo "💾 Sauvegardé. Au revoir !"
      break
    let reponse = await agent.run(input)
    echo "\n📁 Agent> ", reponse

waitFor main()
```

### 7.5. Améliorations proposées

1. **Sérialisation complète** : Pouvoir sauvegarder non seulement la mémoire mais tout l'état de l'agent (config, noms d'outils enregistrés, paramètres hooks) pour reconstituer un agent identique.
2. **Hot-reload des outils** : Ajouter/retirer des outils à chaud pendant l'exécution de l'agent sans le recréer.
3. **Checkpoint/restore** : Sauvegarder un « checkpoint» complet (mémoire + état interne) à chaque pas pour permettre le «time travel debugging» — rejouer l'exécution à partir d'un pas arbitraire.
4. **Agent comme service** : Encapsuler l'agent dans un serveur HTTP pour le consommer comme API REST, avec endpoints `/run`, `/history`, `/tools`.
5. **Migration de provider** : Changer de provider sans perdre l'historique : `migrateProvider(agent, newProvider)`.

---


# PARTIE III — FOURNISSEURS LLM

---

---

# Partie III — Fournisseurs

Comment connecter votre agent aux modèles LLM : OpenAI, Anthropic, Ollama, Gemini, et au-delà.

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne — Sauvegarde et restauration (`src/memory/basic_memory.nim`)

#### Sérialisation JSON (lignes 87–112)

```nim
proc saveToDisk*(mem: MemoryHistory, filepath: string) =
  var jMessages = newJArray()
  for m in mem.messages:
    var jMsg = %*{
      "role": $m.role,
      "content": m.content,
      "toolCallId": m.toolCallId
    }
    var jTc = newJArray()
    for tc in m.toolCalls:
      jTc.add(%*{
        "id": tc.id,
        "name": tc.name,
        "arguments": tc.arguments
      })
    jMsg["toolCalls"] = jTc
    jMessages.add(jMsg)

  let data = %*{
    "systemPrompt": mem.systemPrompt,
    "maxTokensOrMessages": mem.maxTokensOrMessages,
    "messages": jMessages
  }
  writeFile(filepath, data.pretty())
```

**Pourquoi `arguments` est une `string` dans le JSON ?**  
Parce que `tc.arguments` contient déjà une chaîne JSON valide (ex: `"{\"x\":5}"`). La sérialiser comme `string` préserve exactement la représentation d'origine. Si on la convertissait en `JsonNode` puis en `string`, l'ordre des clés ou l'espacement pourrait changer — ce qui modifierait le hash ou la signature d'un appel d'outil.

#### Restauration (lignes 117–145)

```nim
proc loadHistoryFromDisk*(filepath: string): MemoryHistory =
  if not fileExists(filepath):
    return newMemoryHistory()          # Pas de fichier → mémoire vierge

  let data = parseFile(filepath)
  var mem = newMemoryHistory(
    data["systemPrompt"].getStr(),
    data["maxTokensOrMessages"].getInt()
  )

  for jMsg in data["messages"]:
    let roleStr = jMsg["role"].getStr()
    let role = case roleStr:
      of "System":    System
      of "User":      User
      of "Assistant": Assistant
      of "Tool":      Tool
      else:          User

    var msg = Message(
      role: role,
      content: jMsg["content"].getStr(),
      toolCallId: jMsg["toolCallId"].getStr()
    )

    for tc in jMsg["toolCalls"]:
      msg.toolCalls.add(ToolCall(
        id: tc["id"].getStr(),
        name: tc["name"].getStr(),
        arguments: tc["arguments"].getStr()
      ))
    mem.messages.add(msg)
```

**Point de vigilance :** `roleStr` est converti via un `case`. Si le JSON contient `"Moderator"` (valeur inconnue), le `else` retombe sur `User`. Cela signifie qu'une corruption JSON ou un fichier généré par une version future avec un nouveau rôle sera silencieusement converti en `User` — ce qui peut masquer des bugs.

### Idées d'amélioration (non implémentées)

- **Checksum de fichier** : Calculer un SHA-256 du contenu et le stocker dans le JSON pour détecter la corruption (accidentelle ou malveillante).
- **Versioning de schema** : Stocker un `"schemaVersion": 1` dans le JSON pour permettre des migrations futures (ex: si on ajoute un champ `createdAt` aux messages).
- **Compression transparente** : Sauvegarder les fichiers avec zstd si leur taille dépasse 100 KO, réduisant le stockage de 5–10×.
- **Sauvegarde incrémentale** : Au lieu de réécrire tout le fichier à chaque message, ajouter les nouveaux messages à la fin (format journal/append-only) pour des temps de sauvegarde en O(1) au lieu de O(n).


---

*Voir aussi : Chapitre 10 (Agent), Chapitre 11 (Hooks), Chapitre 15 (Mémoire).*
