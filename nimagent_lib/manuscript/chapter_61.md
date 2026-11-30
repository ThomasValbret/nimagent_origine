# Chapter 61 – Quick Reference Card

## 🎓 Guide du débutant

Ce chapitre est une **carte de référence rapide** : une page unique à consulter quand vous codez, sans lire les 60 chapitres.

---

## Types fondamentaux

```nim
type
  Message* = object
    role*: Role              ## System, User, Assistant, Tool
    content*: string
    tool_calls*: seq[ToolCall]
    metadata*: JsonNode

  Role* = enum
    System, User, Assistant, Tool

  ToolCall* = object
    id*: string
    name*: string
    arguments*: string       ## JSON string

  Agent* = ref object
    memory*: MemoryHistory
    provider*: LLMProvider
    tools*: ToolRegistry
    hooks*: RuntimeHooks
    config*: AgentConfig

  AgentConfig* = object
    apiKey*: string
    model*: string
    provider*: string
    max_context_tokens*: int
    auto_save*: bool
```

---

## Créer un agent

```nim
import nimagent

let agent = initAgent(
  provider = newOllamaProvider(model = "llama3.2:3b"),
  systemPrompt = "Tu es un assistant utile."
)
let response = await agent.run("Bonjour !")
echo response
```

---

## Déclarer un outil

```nim
import nimagent
import nimagent/tools/registry

proc calculator*(expression: string): string {.llmTool.} =
  ## Évalue une expression mathématique
  result = $eval(expression)

let registry = newToolRegistry()
registry.register(calculator)
```

---

## Mémoire

```nim
# Mémoire basique (sliding window)
let mem = newMemoryHistory("Tu es un assistant.")
mem.addMessage(Message(role: User, content: "Bonjour"))
mem.saveToDisk("session.json")

# RAG vectoriel
let store = newInMemoryStore()
store.add("doc1", "Contenu du document", embedding = @[0.1, 0.2, ...])
let similar = store.search("requête", topK = 3)
```

---

## Swarm

```nim
import nimagent/swarm/bus

let bus = newEventBus()

# Publier
await bus.publish(SwarmMessage(
  topic: "task.completed",
  sender: "agent_A",
  payload: %*{"result": "ok"}
))

# S'abonner
bus.subscribe("task.completed") do(msg: SwarmMessage):
  echo msg.sender, " a terminé"
```

---

## Providers

```nim
let p1 = newOllamaProvider(model = "llama3.2:3b")
let p2 = newOpenAIProvider(apiKey = key, model = "gpt-4o")
let p3 = newAnthropicProvider(apiKey = key, model = "claude-3-haiku")
let p4 = newGeminiProvider(apiKey = key, model = "gemini-1.5-flash")
let p5 = newLlamaCppProvider(baseUrl = "http://localhost:8080")
let p6 = newLMStudioProvider(baseUrl = "http://localhost:1234/v1")
```

---

## Harness (M1–M7)

```nim
import nimagent/harness/orchestrator

let h = initHarnessOrchestrator()

# Accéder aux variables
h.current_vars.v1_precision   # 0.0–1.0
h.current_vars.v3_fatigue_level
h.current_vars.v5_urgency

# Démarrer le dashboard
await startDashboardServer(h, 8080)
```

---

## Sécurité

```nim
import nimagent/harness/safety_invariants

var safety = initSafetyInvariant(level = slStandard)
let (ok, reason) = safety.validateAction(action, stateVars)
if not ok:
  echo "Bloqué : ", reason
```

---

## Résilience HTTP

```nim
import nimagent/resilience/http_client

let client = newResilientHttpClient(
  maxRetries = 3,
  baseDelayMs = 500,
  circuitThreshold = 5
)
let response = await client.resilientPost(url, body)
```

---

## Validation JSON Schema

```nim
import nimagent/validation/json_schema

let schema = %*{
  "type": "object",
  "properties": {"x": {"type": "integer"}, "y": {"type": "integer"}},
  "required": ["x", "y"]
}
let errors = validateJson(%*{"x": 5}, schema)
# errors = @["Missing required field: y"]
```

---

## Tableau des fichiers source par fonctionnalité

| Fonctionnalité | Fichier source | Chapitre |
|---|---|---|
| Agent ReAct | `src/agent.nim` | 10 |
| Messages | `src/messages.nim` | 8 |
| Config | `src/config.nim` | 9 |
| Ollama | `src/providers/ollama.nim` | 13 |
| OpenAI | `src/providers/openai_compatible.nim` | 54 |
| Registre outils | `src/tools/registry.nim` | 24 |
| Macro llmTool | `src/tools/macros.nim` | 25 |
| EventBus | `src/swarm/bus.nim` | 28 |
| SwarmActor | `src/swarm/actor.nim` | 29 |
| SwarmNode | `src/swarm/node.nim` | 31 |
| Mémoire basique | `src/memory/basic_memory.nim` | 15 |
| Mémoire vectorielle | `src/memory/vector.nim` | 16 |
| Mémoire épisodique | `src/memory/episodic.nim` | 17 |
| Mémoire sémantique | `src/memory/semantic.nim` | 18 |
| Mémoire de travail | `src/memory/working.nim` | 19 |
| Mémoire procédurale | `src/memory/procedural.nim` | 20 |
| Mémoire prospective | `src/memory/prospective.nim` | 21 |
| Letta | `src/memory/letta.nim` | 22 |
| M6 orchestrateur | `src/memory/m6_memory.nim` | 23 |
| Hooks | `src/runtime/hooks.nim` | 11 |
| Tracing | `src/runtime/trace.nim` | 34 |
| Erreurs | `src/runtime/errors.nim` | 34 |
| Security PQC | `src/security/quantum_crypto.nim` | 35 |
| Dashboard HTTP | `src/network/dashboard.nim` | 38 |
| Messaging TCP | `src/network/messaging.nim` | 42 |
| Harness types | `src/harness/harness_types.nim` | 36 |
| Orchestrateur | `src/harness/orchestrator.nim` | 36 |
| M1 Router | `src/harness/m1_router.nim` | 39 |
| M2 State | `src/harness/m2_state.nim` | 39 |
| M3 Gate | `src/harness/m3_gate.nim` | 39 |
| M4 Stop | `src/harness/m4_stop.nim` | 51 |
| M5 Learning | `src/harness/m5_learning.nim` | 51 |
| M8 Swarm | `src/harness/m8_swarm.nim` | 50 |
| M9 Telemetry | `src/harness/m9_telemetry.nim` | 46 |
| M14 Telemetry | `src/harness/m14_telemetry.nim` | 49 |
| M16 Semantic Pointers | `src/harness/m16_semantic_pointers.nim` | 37 |
| M17 World State | `src/harness/m17_world_state.nim` | 47 |
| Kyber Crypto | `src/harness/kyber_crypto.nim` | 53 |
| Cognitive Crypto | `src/harness/cognitive_crypto.nim` | 48 |
| Action Validator | `src/harness/action_validator.nim` | 45 |
| Safety Invariants | `src/harness/safety_invariants.nim` | 57 |
| Harness Dashboard | `src/harness/dashboard.nim` | 56 |
| Validation JSON | `src/validation/json_schema.nim` | 43 |
| Résilience HTTP | `src/resilience/http_client.nim` | 44 |
| HTTP Compat | `src/utils/http_compat.nim` | 55 |
| Async Compat | `src/utils/async_compat.nim` | 58 |
| JSON Compat | `src/utils/json_compat.nim` | 58 |

---

## Compilation

```bash
# Développement (asyncdispatch)
nim c -o:bin/agent src/main.nim

# Production (Chronos)
nim c -d:useChronos -o:bin/agent src/main.nim

# Avec JSON rapide
nim c -d:useJsony -o:bin/agent src/main.nim

# Tous les flags
nim c -d:useChronos -d:useJsony -d:release -o:bin/agent src/main.nim
```

---

*Imprimez ce chapitre et gardez-le à portée de main pendant le développement.*

---

*Voir aussi : Chapitre 59 (Index des modules), Chapitre 60 (Glossaire).*