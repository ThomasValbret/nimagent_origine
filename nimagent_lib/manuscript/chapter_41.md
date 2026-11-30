# Chapter 41 – Testing and Benchmarking Methodology

## 🎓 Guide du débutant

Créer un agent, c'est bien. **Tester** qu'il est fiable, c'est mieux. Ce chapitre donne une méthode systématique pour valider votre agent avant mise en production.

### 36.1. La pyramide des tests d'agent

```
         /\
        /  \     E2E Tests (scénarios complets)
       /____\      ~10 tests
      /      \   (5 min chacun)
     /        \   
    /__________\  Integration Tests (mémoire + outils)
   /            \   ~50 tests
  /______________\   (10 sec chacun)
 /                \
/__________________\ Unit Tests (messages, fonctions)
                      ~200 tests
                      (< 1 sec chacun)
```

### 36.2. Tests unitaires — Les fondations

```nim
# tests/test_messages.nim
import unittest
import nimagent/messages

suite "Messages":
  test "créer un message utilisateur":
    let msg = Message(role: User, content: "Bonjour")
    check msg.role == User
    check msg.content == "Bonjour"
    check msg.toolCalls.len == 0

  test "sérialisation JSON Message":
    let msg = Message(role: Assistant, content: "Réponse", toolCalls: @[
      ToolCall(id: "1", name: "calc", arguments: "{}")
    ])
    let json = msg.toJson()
    check json["role"].getStr == "assistant"
    check json["tool_calls"].len == 1

  test "désérialisation JSON Message":
    let raw = """{"role":"tool","content":"42","tool_call_id":"1"}"""
    let msg = Message.fromJson(parseJson(raw))
    check msg.role == Tool
    check msg.toolCallId == "1"
```

Compile et exécutez :
```bash
nim c -r tests/test_messages.nim
```

### 36.3. Tests d'intégration — L'agent en action

```nim
# tests/test_agent.nim
import nimagent
import nimagent/providers/ollama

suite "Agent ReAct":
  test "agent répond sans outils":
    let provider = newTestProvider(fixedAnswer = "Réponse directe")
    let agent = newAgent("test", provider)
    let result = waitFor agent.run("Question simple")
    check result == "Réponse directe"
    check provider.callCount == 1  # Un seul appel LLM

  test "agent utilise outil calculator":
    let provider = newTestProvider(expectedTool: "calculator")
    let agent = newAgent("test", provider)
    agent.tools.register(calculatorTool())
    let result = waitFor agent.run("Calcule 2+2")
    check result.contains("4")
    check provider.callCount == 2  # Question + résultat outil

  test "context compaction à 80%":
    let provider = newTestProvider(maxTokens: 100)
    let agent = newAgent("test", provider)
    # Injecter 90 tokens de contexte
    for i in 0 ..< 15:
      agent.memory.addMessage(Message(role: User, content: "x" & $i))
    let result = waitFor agent.run("Dernier")
    check agent.memory.messages.len < 15  # Context compacté
```

### 36.4. Tests end-to-end — Scénarios réels

```nim
# tests/test_e2e.nim
suite "Scénarios utilisateur":
  test "réservation de restaurant complète":
    let agent = createRestaurantAgent()
    let result = waitFor agent.run("Réserve une table pour 2 à 19h30")
    check result.contains("réservation confirmée")
    # Vérifier que tous les outils ont été appelés
    check agent.tools.callLog.contains("check_availability")
    check agent.tools.callLog.contains("make_reservation")
    check agent.tools.callLog.contains("send_confirmation")
```

---

## 💻 Référence API

### Outils de test

```nim
proc newTestProvider*(fixedAnswer: string = "",
                      expectedTool: string = "",
                      maxTokens: int = 0): TestProvider
  ## Crée un fournisseur mock pour les tests.

proc assertSteps*(agent: Agent, expected: int)
  ## Vérifie que l'agent a fait exactement N étapes.

proc assertToolsCalled*(agent: Agent, tools: seq[string])
  ## Vérifie que les outils attendus ont été appelés.

proc assertNoError*(agent: Agent)
  ## Vérifie que l'agent n'a pas levé d'exception.
```

---

## 🔬 Expert Corner — Deep Dive

### Tests réels dans le projet

Le dossier `tests/` contient des tests unitaires standard Nim. Il n'y a pas encore de framework de benchmark intégré.

#### Structure actuelle (`tests/`)

```
tests/
├── test_agent.nim        # Tests du cycle ReAct
├── test_tools.nim        # Tests du registre et de la macro llmTool
├── test_memory.nim       # Tests de basic_memory (save/load)
└── test_harness.nim      # Tests du harness (M1–M5)
```

#### Test unitaire basique

```nim
# tests/test_tools.nim
import unittest
import nimagent/tools/registry

suite "Tool Registry":
  test "register tool and retrieve schema":
    let registry = newToolRegistry()
    let tool = calculatorTool()
    registry.register(tool)
    let schema = registry.getToolsSchema()
    check schema.len > 0
    check schema[0]["function"]["name"].getStr() == "calculator"

  test "callTool with valid JSON arguments":
    let registry = newToolRegistry()
    registry.register(addTool())
    let result = waitFor registry.callTool("add", "{\"x\": 5, \"y\": 3}")
    check result == "8"
```

#### Tests de mémoire

```nim
# tests/test_memory.nim
suite "Memory persistence":
  test "save and load roundtrip":
    let mem = newMemoryHistory("system")
    mem.addMessage(Message(role: User, content: "Hello"))
    mem.saveToDisk("test_memory.json")

    let loaded = loadHistoryFromDisk("test_memory.json")
    check loaded.messages.len == 1
    check loaded.messages[0].content == "Hello"
    check loaded.systemPrompt == "system"
```

**Observation :** `loadHistoryFromDisk` ne vérifie pas la somme de contrôle du fichier. Si le fichier `test_memory.json` est corrompu entre `saveToDisk` et `loadHistoryFromDisk`, le parse JSON échouera silencieusement avec un `parseJson` error.

#### Tests du harness

```nim
# tests/test_harness.nim
suite "Harness M1–M3":
  test "M1 routing with high precision":
    let m1 = initRouterM1(baseline = 0.5)
    let vars = StateVariables(v1_precision: 0.9, v2_arousal: 0.3, v5_urgency: 0.0)
    let routing = computeRouting(m1, Observation(), vars)
    check routing.perceptual_gain > 0.8   ## V1=0.9 → gain élevé
    check routing.decision_threshold < 0.6  ## Pas d'urgence → seuil normal

  test "M3 winner-take-all selects highest value policy":
    let gate = initPolicyGateM3(compMethod = cmWinnerTakeAll)
    gate.setPolicies(@[
      Policy(name: "A", base_value: 0.2),
      Policy(name: "B", base_value: 0.8)
    ])
    gate.computeValues(v1 = 1.0, v3 = 0.0, v5 = 0.0)
    check gate.selected_policy.name == "B"
```

### Benchmark manuel

```bash
# Mesurer le temps d'un cycle ReAct
nim c -d:release -o:bin/bench tests/bench_agent.nim
./bin/bench --steps=100 --provider=ollama --model=llama3.2:3b
```

Il n'existe pas encore de benchmark automatisé. Le module `resilience/http_client.nim` pourrait être étendu pour capturer et exporter des métriques (latence, taux d'erreur, tokens/seconde).

### Idées d'amélioration (non implémentées)

1. **Benchmark automatisé** : Créer `tests/benchmark.nim` qui exécute 100 cycles ReAct et exporte un rapport JSON avec latence moyenne, P99, tokens/seconde.
2. **Regression tests** : Enregistrer les réponses attendues d'un agent sur un jeu de prompts fixe. Avant chaque release, vérifier que les réponses n'ont pas divergé (métrique de similarité cosinus).
3. **Chaos testing** : Simuler artificiellement des pannes (réseau down 5s, fournisseur qui retourne JSON invalide) pour vérifier la résilience.
4. **Mutation testing** : Outil qui supprime/modifie une ligne de code source et vérifie qu'au moins un test échoue — mesure la qualité de la suite de tests.
5. **Property-based testing** : Utiliser `quickcheck` ou `hypothesis` pour générer des entrées aléatoires et vérifier que `agent.run()` ne crashe jamais.


---

*Ce chapitre est le complément essentiel du chapitre 29 (Tracing) — ensemble ils forment la stack d'observabilité complète.*

---

*Voir aussi : Chapitre 34 (Tracing), Chapitre 39 (Active Inference), Chapitre 44 (Résilience).*
