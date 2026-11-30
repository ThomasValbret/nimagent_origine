# Chapter 67 – Guide de test

## 🎓 Guide du débutant

Comment tester un agent ? Ce chapitre couvre les stratégies de test pour les applications basées sur nimagent.

---

## Tests unitaires

### Tester un outil

```nim
import unittest
import nimagent/tools/registry

suite "Calculator tool":
  test "add two numbers":
    let result = calculator("5 + 3")
    check result == "8"

  test "division by zero":
    expect ValueError:
      discard calculator("5 / 0")
```

Compilez avec :

```bash
nim c -r tests/test_calculator.nim
```

---

### Tester le registre

```nim
suite "Tool Registry":
  test "register and retrieve schema":
    let registry = newToolRegistry()
    registry.register(calculator)
    let schema = registry.getToolsSchema()
    check schema.len > 0
    check schema[0]["function"]["name"].getStr() == "calculator"
```

---

## Tests d'intégration

### Tester l'agent complet

```nim
import unittest
import nimagent
import asyncdispatch

suite "Agent integration":
  test "agent responds to simple prompt":
    let agent = initAgent(
      provider = newOllamaProvider(model = "llama3.2:3b"),
      systemPrompt = "Tu es un assistant concis."
    )
    let response = waitFor agent.run("Quelle est la capitale de la France ?")
    check "Paris" in response
```

> ⚠️ Les tests d'intégration appellent un vrai LLM. Ils sont lents et coûteux. Exécutez-les séparément.

---

## Tests avec mock

### Mocker le provider

```nim
type
  MockProvider = ref object of LLMProvider
    expectedResponse: string

method generate*(p: MockProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async.} =
  result = Message(role: Assistant, content: p.expectedResponse)

suite "Agent with mock":
  test "agent uses tool when prompted":
    let mock = MockProvider(expectedResponse: "weather_tool_call")
    let agent = initAgent(provider = mock)
    let registry = newToolRegistry()
    registry.register(weather)
    agent.tools = registry

    let response = waitFor agent.run("Quel temps fait-il ?")
    check "tool" in response  ## L'agent a tenté d'appeler un outil
```

---

## Tests de mémoire

### Tester la persistance

```nim
suite "Memory persistence":
  test "save and load roundtrip":
    let mem = newMemoryHistory("system")
    mem.addMessage(Message(role: User, content: "Hello"))
    mem.saveToDisk("test_memory.json")

    let loaded = loadHistoryFromDisk("test_memory.json")
    check loaded.messages.len == 1
    check loaded.messages[0].content == "Hello"

  teardown:
    removeFile("test_memory.json")
```

---

## Tests de swarm

### Tester le bus d'événements

```nim
suite "EventBus":
  test "publish and subscribe":
    let bus = newEventBus()
    var received = false

    bus.subscribe("test.topic") do(msg: SwarmMessage):
      received = true

    waitFor bus.publish(SwarmMessage(topic: "test.topic", payload = %*{}))
    check received == true
```

---

## Tests du harness

### Tester les invariants de sécurité

```nim
suite "Safety invariants":
  test "blocks dangerous action":
    var safety = initSafetyInvariant(level = slStandard)
    let action = Action(
      parameters: %*{"dangerous": true}
    )
    let (ok, reason) = safety.validateAction(action, StateVariables())
    check ok == false
    check "dangerous" in reason
```

---

## Tests de charge

### Mesurer la latence

```nim
import std/[times, stats]

suite "Performance":
  test "agent responds within 5 seconds":
    let agent = initAgent(provider = newOllamaProvider())
    let t0 = epochTime()
    discard waitFor agent.run("Test")
    let t1 = epochTime()
    check (t1 - t0) < 5.0
```

---

## CI/CD

### GitHub Actions

```yaml
# .github/workflows/test.yml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Setup Nim
        uses: jiro4989/setup-nim-action@v1
        with:
          nim-version: '2.0.0'
      - name: Install dependencies
        run: nimble install -y
      - name: Run unit tests
        run: nim c -r tests/test_*.nim
      - name: Run integration tests
        run: nim c -r tests/integration/test_*.nim
        env:
          OLLAMA_MODEL: llama3.2:3b
```

---

## Bonnes pratiques

1. **Séparez unitaires et intégration** : Les tests unitaires sont rapides. Les tests d'intégration appellent des LLM réels.
2. **Utilisez des mocks** : Ne dépensez pas de tokens API dans les tests unitaires.
3. **Testez la mémoire** : Vérifiez que `saveToDisk` / `loadHistoryFromDisk` préservent les données.
4. **Testez les erreurs** : Vérifiez que l'agent gère les timeouts, les réponses invalides, et les outils manquants.
5. **Testez le harness** : Vérifiez que M4 bloque bien les actions dangereuses.
6. **Couverture** : Visez 80%+ de couverture sur le code métier (outils, hooks, logique métier).

---

*Ce chapitre couvre le cycle de test complet : unitaires, intégration, mocks, mémoire, swarm, harness, performance, et CI/CD.*

---

*Voir aussi : Chapitre 41 (Testing et benchmarking), Chapitre 34 (Tracing/erreurs), Chapitre 66 (Déploiement).*