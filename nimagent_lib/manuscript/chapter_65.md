# Chapter 65 – Migration depuis Python et LangChain

## 🎓 Guide du débutant

Vous venez de Python/LangChain et voulez passer à Nim/nimagent ? Ce chapitre compare les deux écosystèmes.

---

## Comparaison rapide

| Aspect | Python + LangChain | Nim + nimagent |
|---|---|---|
| **Langage** | Interprété, dynamique | Compilé, statiquement typé |
| **Vitesse** | Lente (GIL) | Rapide (binaire natif) |
| **Async** | `asyncio` + GIL | `asyncdispatch` / Chronos (pas de GIL) |
| **Typage** | Duck typing | Statique avec inférence |
| **Mémoire** | GC non déterministe | ARC / ORC déterministe |
| **Déploiement** | Docker + Python + pip | Binaire unique, 0 dépendance |
| **Macros** | Limitées (décorateurs) | Puissantes (`llmTool`) |
| **Taille binaire** | ~200MB+ (interpréteur + libs) | ~5–20MB |
| **Temps de démarrage** | 1–3 secondes | 10–50 ms |

---

## Concepts équivalents

### Agent

**LangChain (Python)** :

```python
from langchain.agents import AgentExecutor, create_react_agent
from langchain_openai import ChatOpenAI
from langchain.tools import Tool

llm = ChatOpenAI(model="gpt-4")
tools = [Tool(name="calculator", func=eval, description="...")]
agent = create_react_agent(llm, tools, prompt)
executor = AgentExecutor(agent=agent, tools=tools)
result = executor.invoke({"input": "2+2"})
```

**nimagent (Nim)** :

```nim
import nimagent

let agent = initAgent(
  provider = newOpenAIProvider(apiKey = key, model = "gpt-4"),
  systemPrompt = "Tu es un assistant."
)
let registry = newToolRegistry()
registry.register(calculator)
agent.tools = registry
let result = await agent.run("2+2")
```

**Différence** : En Nim, l'agent est un objet typé (`ref object`), pas un dictionnaire. Le compilateur vérifie que `agent.tools` est bien un `ToolRegistry`.

---

### Mémoire (Conversation)

**LangChain** :

```python
from langchain.memory import ConversationBufferMemory

memory = ConversationBufferMemory()
memory.chat_memory.add_user_message("Bonjour")
memory.chat_memory.add_ai_message("Salut !")
```

**nimagent** :

```nim
let mem = newMemoryHistory("Tu es un assistant.")
mem.addMessage(Message(role: User, content: "Bonjour"))
mem.addMessage(Message(role: Assistant, content: "Salut !"))
```

**Différence** : `MemoryHistory` est la mémoire de base. Pour le RAG, utilisez `InMemoryStore` (chapitre 16).

---

### Outils

**LangChain** :

```python
from langchain.tools import tool

@tool
def calculator(expression: str) -> str:
    """Évalue une expression mathématique."""
    return str(eval(expression))
```

**nimagent** :

```nim
proc calculator*(expression: string): string {.llmTool.} =
  ## Évalue une expression mathématique
  result = $eval(expression)
```

**Différence** : La macro `llmTool` génère automatiquement le schéma JSON à la compilation. Pas besoin de maintenir un docstring séparé.

---

### Embeddings / RAG

**LangChain** :

```python
from langchain.vectorstores import Chroma
from langchain.embeddings import OpenAIEmbeddings

embeddings = OpenAIEmbeddings()
db = Chroma.from_documents(docs, embeddings)
results = db.similarity_search("requête", k=3)
```

**nimagent** :

```nim
let store = newInMemoryStore()
store.add("doc1", "Contenu", embedding = @[0.1, 0.2, ...])
let results = store.search("requête", topK = 3)
```

**Différence** : `InMemoryStore` est intégré (pas besoin de ChromaDB externe). Pour la production, remplacez par un backend persistant.

---

### Chains (chaînes de traitement)

**LangChain** :

```python
from langchain.chains import LLMChain, SimpleSequentialChain

chain = SimpleSequentialChain(chains=[chain1, chain2, chain3])
result = chain.run("input")
```

**nimagent** :

```nim
# Pas de concept "chain" explicite. Utilisez le swarm :
let bus = newEventBus()
let agent1 = newSwarmActor("extractor", bus)
let agent2 = newSwarmActor("analyzer", bus)
# Agent1 publie → Agent2 reçoit et traite
```

**Différence** : nimagent n'a pas de concept de "chain" figée. La coordination se fait via le swarm (pub/sub) ou via la mémoire partagée.

---

### Streaming

**LangChain** :

```python
for chunk in llm.stream("Bonjour"):
    print(chunk.content, end="")
```

**nimagent** :

```nim
# Streaming pas encore implémenté natif
# Workaround : diviser la requête en segments
```

**Différence** : Le streaming n'est pas encore supporté dans nimagent. C'est une limitation documentée.

---

## Pièges courants pour les développeurs Python

### 1. Indentation vs `end`

**Python** :

```python
if x > 0:
    print("positif")
```

**Nim** :

```nim
if x > 0:
  echo "positif"
# Pas de `end` pour if, mais nécessaire pour proc/types
```

### 2. Liste vs seq

**Python** :

```python
my_list = [1, 2, 3]
my_list.append(4)
```

**Nim** :

```nim
var mySeq = @[1, 2, 3]
mySeq.add(4)  # Pas "append", c'est "add"
```

### 3. Dictionnaire vs Table

**Python** :

```python
my_dict = {"key": "value"}
print(my_dict["key"])
```

**Nim** :

```nim
import std/tables
var myTable = {"key": "value"}.toTable
echo myTable["key"]
# Ou : myTable.getOrDefault("key", "default")
```

### 4. Exceptions

**Python** :

```python
try:
    risky()
except Exception as e:
    print(e)
```

**Nim** :

```nim
try:
  risky()
except CatchableError as e:
  echo e.msg
```

### 5. Async/await

**Python** :

```python
import asyncio

async def main():
    result = await fetch()

asyncio.run(main())
```

**Nim** :

```nim
proc main() {.async.} =
  let result = await fetch()

waitFor main()
```

**Attention** : En Nim, `waitFor` bloque jusqu'à la fin. `asyncCheck` pour le fire-and-forget.

---

## Équivalents des bibliothèques Python

| Python | Nim (nimagent) |
|---|---|
| `langchain.agents` | `nimagent` (Agent, ReAct) |
| `langchain.tools` | `nimagent/tools/registry` |
| `langchain.memory` | `nimagent/memory/*` |
| `langchain.vectorstores` | `nimagent/memory/vector` |
| `langchain.llms.OpenAI` | `nimagent/providers/openai_compatible` |
| `langchain.chains` | Swarm + mémoire partagée |
| `langchain.callbacks` | `nimagent/runtime/hooks` |
| `langchain.prompts` | `systemPrompt` + `MemoryHistory` |
| `openai` | `nimagent/providers/openai_compatible` |

---

## Avantages de la migration

1. **Performance** : 10–100× plus rapide selon les benchmarks
2. **Déploiement** : Un seul binaire, pas d'environnement Python à gérer
3. **Sûreté** : Le compilateur attrape les erreurs de type avant l'exécution
4. **Taille** : Binaire final ~5–20MB vs ~200MB+ avec Python
5. **Mémoire** : ARC déterministe, pas de GC aléatoire
6. **Macros** : `llmTool` génère le schéma JSON automatiquement

---

## Inconvénients de la migration

1. **Écosystème** : Moins de bibliothèques tierces que Python
2. **Streaming** : Pas encore supporté nativement
3. **Debugging** : Moins d'outils de debugging que Python
4. **Courbe d'apprentissage** : Syntaxe Nim différente (mais proche de Python)
5. **Embeddings** : Pas de modèles d'embedding intégrés (dépendance externe)

---

*Ce chapitre est un pont entre deux écosystèmes. Pour apprendre Nim de zéro, commencez par les chapitres 1–5.*

---

*Voir aussi : Chapitre 1 (Introduction à Nim), Chapitre 6 (Introduction à nimagent), Chapitre 62 (Démarrage en 5 minutes).*