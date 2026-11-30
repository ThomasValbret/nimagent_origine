## Chapitre 10 — L'Agent : Le cœur de nimagent

### 5.1. AgentConfig — Configuration complète

`AgentConfig` contrôle le comportement du cycle ReAct. Chaque paramètre a un impact direct sur les performances et la qualité des réponses :

```nim
type
  AgentConfig* = object
    maxSteps*: int           # Maximum d'itérations ReAct (défaut: 50)
    maxContextTokens*: int   # Seuil de compaction du contexte en tokens (0 = auto-découverte)
    enableTracing*: bool     # Activer le traçage colored console+fichier (défaut: true)
    compactEvery*: int       # Compacter le contexte tous les N pas (défaut: 10, 0=désactivé)
    systemPrompt*: string    # Prompt système par défaut (défaut: "You are a helpful AI assistant.")
```

**Stratégies de configuration :

| Cas d'usage | maxSteps | maxContextTokens | compactEvery | enableTracing |
|-------------|----------|-----------------|--------------|---------------|
| Chat simple | 10 | 30000 | 5 | true |
| Agent avec outils | 50 | 60000 | 10 | true |
| Agent codeur | 100 | 100000 | 20 | true |
| Production (silencieux) | 50 | 60000 | 10 | false |

Exemple de configuration personnalisée :
```nim
let config = AgentConfig(
  maxSteps: 100,
  maxContextTokens: 0, # Auto-détection de la fenêtre du modèle
  enableTracing: true,
  compactEvery: 15,
  systemPrompt: "Tu es un expert en programmation Nim. Tu écris du code compilable."
)
```

### 5.2. Le type Agent — Tous les champs expliqués

```nim
type
  Agent* = ref object
    name*: string          # Nom unique (pour traces et debugging)
    provider*: LLMProvider # Fournisseur LLM (Ollama, OpenAI, etc.)
    memory*: MemoryHistory # Historique de conversation
    tools*: ToolRegistry   # Registre d'outils disponibles
    config*: AgentConfig   # Configuration du cycle
    hooks*: RuntimeHooks   # Points d'extension
    skills*: SkillManager  # Gestionnaire de compétences
    forceJson*: bool       # Forcer la réponse en JSON
```

Chaque champ a un rôle précis :
- **name** : Utilisé dans les traces. Permet d'identifier l'agent dans un swarm.
- **provider** : Le moteur LLM. Détermine quel modèle est utilisé et comment les requêtes sont formatées.
- **memory** : L'historique des messages. C'est la «mémoire à court terme» de l'agent.
- **tools** : L'ensemble d'outils que l'agent peut appeler. Le LLM reçoit automatiquement le schéma JSON de ces outils.
- **config** : Les limites du cycle (pas max, compaction, etc.).
- **hooks** : Les fonctions appelées à chaque étape du cycle (sécurité, logging, transformation).
- **skills** : Les fichiers .md chargés dynamiquement et injectés dans le contexte comme connaissances additionnelles.
- **forceJson** : Demande au LLM de répondre en JSON (utile pour le parsing structuré).

### 5.3. newAgent() — Constructeur et ses paramètres

```nim
proc newAgent*(
  name: string,
  provider: LLMProvider,
  memory: MemoryHistory = nil,      # nil → crée un nouveau MemoryHistory
  tools: ToolRegistry = nil,        # nil → crée un nouveau ToolRegistry
  config: AgentConfig = defaultConfig(),
  hooks: RuntimeHooks = nil,        # nil → hooks vides
  skills: SkillManager = nil,       # nil → SkillManager vide
  forceJson: bool = false
): Agent
```

Le constructeur est permissif : tous les paramètres sauf `name` et `provider` ont des valeurs par défaut. Cela permet de démarrer simplement :

```nim
# Version minimale
let agent = newAgent("ChatBot", newOllamaProvider())

# Version complète
let agent = newAgent(
  name = "ExpertNim",
  provider = newOpenAIProvider(getApiKey("openai"), "gpt-4o"),
  memory = loadFromDisk("conversation_precedente.json"),
  tools = monRegistre,
  config = AgentConfig(maxSteps: 100, systemPrompt: "Expert Nim..."),
  hooks = mesHooksSecurite,
  skills = newSkillManager("skills/nim_expert"),
  forceJson = false
)
```

### 5.4. Le cycle ReAct — Diagramme et explication détaillée

Le cœur de l'agent est la boucle **ReAct** (Reason + Act). Voici le diagramme complet :

```
                    ┌──────────────────────┐
                    │   Agent.run(prompt)   │
                    └──────────┬───────────┘
                               │
                    ┌──────────▼───────────┐
                    │  Ajouter Message     │
                    │  (User, prompt)      │
                    └──────────┬───────────┘
                               │
              ┌────────────────▼────────────────┐
              │     BOUCLE ReAct (étapes 1..N)  │◄──────────┐
              │                                 │           │
              │  1. Compacter le contexte ?     │           │
              │     (si steps % compactEvery=0) │           │
              │                                 │           │
              │  2. Construire le contexte       │           │
              │     (memory.buildContext +      │           │
              │      skills.getSkillPrompt +    │           │
              │      tools.getToolsSchema)      │           │
              │                                 │           │
              │  3. Hook beforeInference        │           │
              │     (peut bloquer)              │           │
              │                                 │           │
              │  4. Appel LLM                   │           │
              │     provider.generate(context,  │           │
              │       toolsSchema, forceJson)   │           │
              │                                 │           │
              │  5. Hook afterInference          │           │
              │                                 │           │
              │  6. La réponse a des toolCalls? │           │
              │     ┌─ OUI ──────────────────┐   │           │
              │     │ 7. Hook beforeToolCall │   │           │
              │     │ 8. Exécuter l'outil    │   │           │
              │     │ 9. Hook afterToolCall  │   │           │
              │     │ 10. Ajouter résultat   │───┼───────────┘
              │     └───────────────────────┘   │
              │                                 │
              │     ┌─ NON ─────────────────┐   │
              │     │ Réponse finale !      │   │
              │     │ Ajouter au contexte   │   │
              │     │ isDone = true         │   │
              │     └───────────────────────┘   │
              │                                 │
              │  11. Hook onCycleEnd            │
              └─────────────────────────────────┘
                               │
                    ┌──────────▼───────────┐
                    │  Retourner réponse   │
                    └──────────────────────┘
```

**Cycle de vie d'un pas ReAct :

1. **Compaction** (si nécessaire) : Si `steps mod compactEvery == 0`, les anciens messages sont résumés pour rester sous `maxContextTokens` (ou la limite du modèle si 0).
2. **Construction du contexte** : L'historique est assemblé + les compétences actives + le schéma des outils.
3. **Hook beforeInference** : Point d'extension. Retourne `false` pour bloquer l'appel LLM.
4. **Appel LLM** : Le contexte complet est envoyé au fournisseur.
5. **Hook afterInference** : Point d'extension après réception de la réponse.
6. **Traitement** : Si la réponse contient des toolCalls → exécuter les outils. Sinon → réponse finale.
7-9. **Exécution d'outils** : Avec hooks de sécurité.
10. **Boucle** : Le résultat de l'outil est ajouté au contexte, et on recommence.
11. **Hook onCycleEnd** : Appelé à chaque fin de cycle, même si la réponse n'est pas finale.

### 5.5. run() et chat() — Exécution d'une tâche

```nim
proc run*(agent: Agent, prompt: string): Future[string] {.async.}
proc chat*(agent: Agent, prompt: string): Future[string] {.async.}
```

`chat()` est un alias pour `run()`. Les deux font exactement la même chose.

Exemple d'utilisation simple :
```nim
let reponse = await agent.run("Explique-moi les closures en Nim")
echo reponse
```

Exemple dans une boucle REPL :
```nim
proc repl(agent: Agent) {.async.} =
  while true:
    stdout.write("Vous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    if input == "/quit": break
    if input == "/save":
      agent.memory.saveToDisk("conversation.json")
      echo "Conversation sauvegardée."
      continue
    let reponse = await agent.run(input)
    echo "Agent> ", reponse
```

### 5.6. compactContext() — Gestion de la fenêtre de contexte

La compaction est le mécanisme qui empêche le contexte de croître indéfiniment :

```nim
proc compactContext*(agent: Agent): Future[void] {.async.}
```

**Comment ça fonctionne :
1. Calcule le nombre total de caractères dans l'historique
2. Si `totalTokens < seuil_limite` → rien à faire
3. Sinon, garde les 12 derniers messages intacts
4. Résume les messages plus anciens en un seul message `[SUMMARY] ...`
5. Le résumé est généré par le LLM lui-même

**Quand elle se déclenche :
- Automatiquement : tous les `compactEvery` pas (défaut: 10)
- Manuellement : `await agent.compactContext()`

Exemple de personnalisation :
```nim
let config = AgentConfig(
  maxContextTokens: 4000,   # Compaction plus agressive (forcée)
  compactEvery: 5           # Plus fréquent
)
```

### 5.7. setSystemPrompt() — Prompt système dynamique

```nim
proc setSystemPrompt*(agent: Agent, prompt: string)
```

Modifie le prompt système **à chaud**. Le prompt système est le premier message de l'historique, envoyé à chaque appel LLM.

```nim
# Changer de personnalité
agent.setSystemPrompt("Tu es un poète qui répond en alexandrins.")

# Réinitialiser
agent.setSystemPrompt("Tu es un assistant utile et concis.")
```

Cas d'usage avancé — changement de contexte dynamique :
```nim
# L'agent change de rôle selon la tâche
proc switchToCodeMode(agent: Agent) =
  agent.setSystemPrompt """Tu es un compilateur Nim vivant.
L'utilisateur t'envoie du code. Tu le compiles mentalement et réponds :
- Si le code compile : "✅ Compilation réussie"
- Si erreur : l'erreur exacte avec ligne et colonne
"""

proc switchToChatMode(agent: Agent) =
  agent.setSystemPrompt "Tu es un assistant conversationnel amical."
```

### 5.8. Exemple complet : agent conversationnel interactif

Voici un agent complet avec mémoire persistante, outil personnalisé, et boucle interactive :

```nim
import nimagent

# Outil personnalisé : génère un nombre aléatoire
proc randomTool(): Future[string] {.async.} =
  import std/random
  randomize()
  let n = rand(1..100)
  return $n

let registry = newToolRegistry()
registry.register(Tool(
  name: "random_number",
  description: "Génère un nombre aléatoire entre 1 et 100",
  schema: %*{"type": "object", "properties": {}, "required": []},
  action: proc(args: JsonNode): Future[string] {.async, closure.} =
    return await randomTool()
))

let agent = newAgent(
  name = "AssistantInteractif",
  provider = newOllamaProvider(model = "llama3.2"),
  tools = registry,
  config = AgentConfig(
    maxSteps: 30,
    enableTracing: true,
    systemPrompt: "Tu es un assistant utile. Tu peux générer des nombres aléatoires."
  )
)

# Charger une conversation précédente si elle existe
if fileExists("conversation.json"):
  agent.memory = loadFromDisk("conversation.json")
  echo "Conversation précédente chargée."

proc repl() {.async.} =
  echo "=== Agent Interactif (tapez /quit pour quitter) ==="
  while true:
    stdout.write("\nVous> ")
    stdout.flushFile()
    let input = readLine(stdin)
    case input:
    of "/quit":
      agent.memory.saveToDisk("conversation.json")
      echo "Conversation sauvegardée. Au revoir !"
      break
    of "/clear":
      agent.memory = newMemoryHistory()
      echo "Mémoire effacée."
    of "/history":
      for m in agent.memory.messages:
        echo m.role, ": ", m.content[0..<min(80, m.content.len)]
    else:
      let reponse = await agent.run(input)
      echo "\nAgent> ", reponse

waitFor repl()
```

### 5.9. Améliorations proposées

1. **Streaming** : Ajouter un callback `onToken(proc(token: string))` pour recevoir les tokens au fur et à mesure, permettant un affichage en temps réel.
2. **Parallélisme d'outils** : Quand le LLM retourne plusieurs toolCalls, les exécuter en parallèle avec `allFutures` plutôt que séquentiellement.
3. **Timeout par step** : Un timeout configurable par itération ReAct pour éviter qu'un appel LLM bloquant ne fige l'agent.
4. **Métriques intégrées** : Un objet `AgentMetrics` collectant automatiquement : nombre d'appels LLM, tokens utilisés, temps par étape, taux de succès des outils.
5. **Recovery avancé** : Quand la compaction échoue, tenter un résumé progressif (par blocs de 5 messages) plutôt que d'abandonner.
6. **Prompt chaining** : Permettre à `run()` de chaîner automatiquement les prompts — quand l'agent identifie une sous-tâche, il peut la déléguer à un sous-agent.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du cycle ReAct (`src/agent.nim`)

#### Cycle complet (lignes 188–260)

```nim
proc run*(agent: Agent, prompt: string): Future[string] {.async.} =
  ## Execute a full agent cycle (ReAct loop).
  ## 1. Add user message to memory
  ## 2. Loop: build context → LLM inference → tool calls or final response
  ## 3. Compact context periodically
  ## 4. Return final text response
  
  # Inject active skills into context if available
  agent.skills.loadSkills()
  let skillPrompt = agent.skills.getSkillPrompt()
  agent.memory.addMessage(Message(role: User, content: prompt))

  var isDone = false
  var steps = 0
  var finalResponse = ""

  while not isDone and steps < agent.config.maxSteps:
    steps += 1

    # Periodic compaction
    if agent.config.compactEvery > 0 and steps mod agent.config.compactEvery == 0:
      await agent.compactContext()

    let context = agent.memory.buildContext(ragContext = skillPrompt)
    let toolsSchema = if agent.tools != nil and agent.tools.tools.len > 0:
                        agent.tools.getToolsSchema()
                      else:
                        nil

    # Hook: beforeInference
    if agent.hooks.beforeInference != nil:
      let shouldContinue = await agent.hooks.beforeInference(agent, context)
      if not shouldContinue:
        traceInfo(agent.name, "Inference blocked by hook")
        break

    # LLM Call
    var response: Message
    try:
      response = await agent.provider.generate(
        context,
        toolsSchema = toolsSchema,
        forceJson = agent.forceJson
      )
    except CatchableError as e:
      traceError(agent.name, "LLM Error: " & e.msg)
      if agent.hooks.onError != nil:
        await agent.hooks.onError(agent, e)
      return "Error: " & e.msg

    # Hook: afterInference
    if agent.hooks.afterInference != nil:
      await agent.hooks.afterInference(agent, response)

    if response.toolCalls.len > 0:
      # Tool calling phase
      agent.memory.addMessage(response)
      for tc in response.toolCalls:
        # Hook: beforeToolCall
        if agent.hooks.beforeToolCall != nil:
          var argsNode = newJObject()
          try:
            if tc.arguments.len > 0:
              argsNode = parseJson(tc.arguments)
          except Exception as e:
            traceError(agent.name, "Invalid tool JSON from LLM: " & e.msg)
          let shouldCall = await agent.hooks.beforeToolCall(agent, tc.name, argsNode)
          if not shouldCall:
            traceInfo(agent.name, "Tool call blocked by hook: " & tc.name)
            continue

        traceAction(agent.name, "Tool call: " & tc.name)
        let result = await agent.tools.callTool(tc.name, tc.arguments)

        # Hook: afterToolCall
        if agent.hooks.afterToolCall != nil:
          await agent.hooks.afterToolCall(agent, tc.name, result)

        agent.memory.addMessage(Message(
          role: Tool,
          content: result,
          toolCallId: tc.id
        ))
    else:
      # Final response
      agent.memory.addMessage(response)
      finalResponse = response.content
      isDone = true

    # Hook: onCycleEnd
    if agent.hooks.onCycleEnd != nil:
      await agent.hooks.onCycleEnd(agent, steps, finalResponse)
```

**Que se passe-t-il ici, ligne par ligne :**

| Lignes | Action | Pourquoi c'est important |
|---|---|---|
| 189 | `skills.loadSkills()` | Charge les compétences actives **avant** chaque run — les skills peuvent changer dynamiquement |
| 190 | `skillPrompt` | Le prompt des skills est injecté comme **RAG context** dans `buildContext()` |
| 196–197 | `isDone` / `steps` | La boucle s'arrête soit par réponse finale (`isDone = true`), soit par `maxSteps` atteint |
| 200–201 | `compactContext()` | Déclenché périodiquement (tous les `compactEvery` pas) pour éviter le dépassement de contexte |
| 203 | `buildContext(ragContext = skillPrompt)` | La mémoire est construite **avec** le contexte RAG des skills — c'est l'injection de connaissances |
| 204–207 | `toolsSchema` | Les outils ne sont envoyés au LLM que s'ils existent et ne sont pas vides — économie de tokens |
| 210–214 | `beforeInference` | Le hook peut **bloquer** l'inférence entière (retourne `false` → `break`) |
| 218–221 | `generate(..., forceJson)` | `forceJson` force le provider à retourner du JSON structuré, pas du texte libre |
| 223–226 | `onError` | Le hook d'erreur est appelé **avant** le retour — permet de logger, notifier, ou retry |
| 233–235 | `afterInference` | Le hook voit la réponse complète du LLM, y compris les `toolCalls` |
| 237–262 | Tool loop | Pour chaque `ToolCall`, on appelle `beforeToolCall` → si bloqué, on `continue` (pas d'erreur) |
| 252–257 | `Message(role: Tool, toolCallId: tc.id)` | Le résultat de l'outil est lié à l'appel via `toolCallId` — le LLM sait quel résultat correspond à quelle demande |
| 263–266 | `onCycleEnd` | Appelé à chaque fin de cycle, même si pas terminé — utile pour les métriques temps réel |

#### Compaction de contexte (`compactContext`, lignes 81–129)

Le problème : un LLM a une fenêtre de contexte limitée (4096, 16k, 128k tokens). Quand l'historique dépasse 80% de cette capacité, il faut résumer.

```nim
proc compactContext*(agent: Agent): Future[void] {.async.} =
  var totalTokens = 0
  for m in agent.memory.messages:
    totalTokens += agent.provider.countTokens(m.content)
    for tc in m.toolCalls:
      totalTokens += agent.provider.countTokens(tc.arguments)

  var limit = agent.config.maxContextTokens
  if limit <= 0:
    limit = await agent.provider.getMaxContextTokens()
    agent.config.maxContextTokens = limit

  let threshold = int(float(limit) * 0.8)

  if totalTokens < threshold:
    return  # Pas besoin de compacter

  var actualKeepCount = 12
  # Adjust to avoid breaking Assistant → Tool call chains
  while actualKeepCount < agent.memory.messages.len:
    let oldestKept = agent.memory.messages[^actualKeepCount]
    if oldestKept.role == Tool:
      actualKeepCount += 1  # Garder le Tool + son Assistant précédent
    elif oldestKept.role == Assistant and oldestKept.toolCalls.len > 0:
      break  # Ne pas couper un appel d'outil en plein milieu
    else:
      break

  let toSummarize = agent.memory.messages[0 .. ^(actualKeepCount + 1)]
  let summaryContext = @[Message(role: System,
    content: "Summarize very briefly the key points...")] & toSummarize

  let summary = await agent.provider.generate(summaryContext)
  var newMessages: seq[Message] = @[]
  newMessages.add(Message(role: System, content: "[SUMMARY] " & summary.content))
  newMessages &= agent.memory.messages[^actualKeepCount .. ^1]
  agent.memory.messages = newMessages
```

**Logique de protection des chaînes Tool :**

| Scénario | Action | Raison |
|---|---|---|
| `oldestKept.role == Tool` | `actualKeepCount += 1` | Un message `Tool` doit être précédé de son appel `Assistant` — ne pas couper la paire |
| `Assistant` avec `toolCalls.len > 0` | `break` | On est sur un appel d'outil — on garde tout depuis cet Assistant |
| Sinon | `break` | On peut résumer jusqu'à ce point |

#### Auto-save et restauration (`newAgent`, lignes 71–79)

```nim
if autoSave:
  finalConfig.autoSaveMemory = true
  if finalConfig.autoSavePath == "agent_memory.json":
    finalConfig.autoSavePath = name & "_memory.json"

let mem = if memory != nil:
            memory
          elif finalConfig.autoSaveMemory:
            let loaded = loadHistoryFromDisk(finalConfig.autoSavePath)
            loaded.systemPrompt = finalConfig.systemPrompt
            loaded
          else:
            newMemoryHistory(finalConfig.systemPrompt)
```

**Flux :** `autoSave: true` → `loadFromDisk` → si fichier existe, restauration complète de l'historique → si absent, nouvelle mémoire vierge. Le `systemPrompt` est réinjecté après chargement pour s'assurer qu'il est à jour avec la config.

### Idées d'amélioration

1. **Streaming compaction** : Compacter par morceaux (chunked summary) pour les conversations très longues (100k+ tokens) au lieu d'un seul appel LLM.
2. **Hierarchical summaries** : Maintenir plusieurs niveaux de résumés (5min, 1h, 1j) pour des récupérations granulaires.
3. **Parallel tool execution** : Quand un Assistant demande 3 outils indépendants, les exécuter en parallèle via `async` plutôt que séquentiellement.
4. **Checkpoint rollback** : Sauvegarder l'état mémoire avant chaque appel d'outil — si l'outil échoue ou est bloqué, rollback au checkpoint.
5. **Dynamic maxSteps** : Adapter `maxSteps` selon la complexité estimée du prompt (longueur, nombre d'outils nécessaires) via une heuristique ou un micro-LLM.

---

*Voir aussi : Chapitre 11 (Hooks), Chapitre 12 (Cycle de vie), Chapitre 33 (Tracing).*
