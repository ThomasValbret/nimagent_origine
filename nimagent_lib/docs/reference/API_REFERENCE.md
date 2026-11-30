# Référence API — nimagent

> Document rapide des procédures et types publics du SDK.

## Types fondamentaux

### Message
```nim
type
  Role* = enum
    System, User, Assistant, Tool

  ToolCall* = object
    id*: string
    name*: string
    arguments*: string  # JSON

  Message* = object
    role*: Role
    content*: string
    images*: seq[string]      # Base64 ou URLs
    toolCallId*: string       # Lien résultat outil
    toolCalls*: seq[ToolCall] # Demandes d’outils de l’Assistant
```

### AgentConfig
```nim
type
  AgentConfig* = object
    maxSteps*: int
    maxContextTokens*: int      # 0 = auto-découverte
    enableTracing*: bool
    compactEvery*: int          # Compaction tout les N pas
    systemPrompt*: string
    model*: string
    heartbeatMs*: int           # 0 = désactivé
    autoSaveMemory*: bool
    autoSavePath*: string
```

### Agent
```nim
type
  Agent* = ref object
    name*: string
    config*: AgentConfig
    provider*: LLMProvider
    memory*: MemoryHistory
    tools*: ToolRegistry
    hooks*: RuntimeHooks
    skills*: SkillManager
    modalities*: set[AgentModality]
    securityLevel*: SecurityLevel
    toolSecurity*: Table[string, SecurityLevel]
    allowedRuntimeConfigs*: set[ConfigFeature]
    forceJson*: bool
```

### LLMProvider (classe de base)
```nim
type LLMProvider* = ref object of RootObj
```
Méthodes virtuelles :
- `generate*(provider, messages, toolsSchema, forceJson): Future[Message]`
- `getEmbedding*(provider, text): Future[seq[float]]`
- `countTokens*(provider, text): int`
- `getMaxContextTokens*(provider): Future[int]`
- `supportsTools*(provider): bool`
- `supportsVision*(provider): bool`
- `isAlive*(provider): Future[bool]`
- `getAvailableModels*(provider): Future[seq[string]]`
- `generateStream*(provider, messages, onChunk, toolsSchema): Future[Message]`

### Tool & ToolRegistry
```nim
type
  ToolStatus* = enum
    tsSuccess, tsError, tsRequiresConfirmation

  ToolResult* = object
    status*: ToolStatus
    data*: string
    metadata*: JsonNode

  ToolAction* = proc(args: JsonNode): Future[ToolResult] {.async, closure.}

  Tool* = object
    name*, description*: string
    schema*: JsonNode          # JSON Schema
    permissions*: ToolPermissions
    action*: ToolAction

  ToolRegistry* = ref object
    tools*: Table[string, Tool]
```

Procédures :
- `newToolRegistry*(): ToolRegistry`
- `register*(registry, tool)`
- `getToolsSchema*(registry): JsonNode`
- `callTool*(registry, name, argsStr): Future[ToolResult]`

### MemoryHistory
```nim
type MemoryHistory* = ref object
  systemPrompt*: string
  messages*: seq[Message]
  maxTokensOrMessages*: int
```
Procédures :
- `newMemoryHistory*(systemPrompt, maxMessages): MemoryHistory`
- `addMessage*(mem, msg)`
- `buildContext*(mem, ragContext): seq[Message]`
- `saveToDisk*(mem, filepath)` / `loadHistoryFromDisk*(filepath): MemoryHistory`

## Procédures principales

### Création d’agent
```nim
proc newAgent*(name: string, provider: LLMProvider, memory = nil, tools = nil,
               config = defaultConfig(), hooks = nil, skills = nil,
               forceJson = false, autoSave = false): Agent
```

### Exécution
```nim
proc chat*(agent: Agent, input: string): Future[string]  # dans agent.nim (non lu ici mais standard)
proc run*(agent: Agent, prompt: string): Future[string]    # idem
```

### Configuration runtime
```nim
proc applyRuntimeConfig*(agent: Agent, config: JsonNode)
proc setSystemPrompt*(agent: Agent, prompt: string)
proc compactContext*(agent: Agent): Future[void]
```

### Sécurité
```nim
proc enableSecurity*(agent: Agent, level = secStandard)     # agent_profiles.nim
proc validateParameters*(gv: GenericValidator, params: JsonNode): ValidationResult # core/security.nim
```

### Macro outil
```nim
macro llmTool*(description: static[string], procDef: untyped): untyped
```
Génère automatiquement une fonction `<nom>Tool()` retournant un objet `Tool` complet.

## Variables d’environnement

| Variable | Usage |
|----------|-------|
| `OPENAI_API_KEY` | Clé OpenAI |
| `ANTHROPIC_API_KEY` | Clé Anthropic |
| `GEMINI_API_KEY` | Clé Gemini |
| `OLLAMA_HOST` | Host Ollama (défaut `localhost:11434`) |
| `LLAMACPP_HOST` | Host llama.cpp (défaut `localhost:8080`) |
| `LMSTUDIO_HOST` | Host LM Studio (défaut `localhost:1234/v1`) |
| `NIMAGENT_SECURITY` | Niveau sécurité runtime |
| `NIMAGENT_MODEL` | Modèle LLM runtime |
| `NIMAGENT_VISION` | Activer vision (`true`/`false`) |

## Hooks Runtime

```nim
type RuntimeHooks* = ref object
  beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool]
  afterInference*: proc(agent: Agent, response: Message): Future[void]
  beforeToolCall*: proc(agent: Agent, toolName: string, args: JsonNode): Future[bool]
  afterToolCall*: proc(agent: Agent, toolName: string, result: ToolResult): Future[void]
  onError*: proc(agent: Agent, error: ref Exception): Future[void]
  onCycleEnd*: proc(agent: Agent, step: int, response: string): Future[void]
```

## Notes

- `safeGetEmbedding` et `safeSearch` retournent des valeurs par défaut en cas d’erreur (pas d’exception).
- `countTokens` par défaut fait `text.len div 4`. Les providers spécialisés peuvent surcharger.
