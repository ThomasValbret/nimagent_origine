# Chapter 62 – Démarrage en 5 minutes

## 🎓 Guide du débutant

Ce chapitre est un **tutoriel pas à pas**. Suivez-le de haut en bas pour avoir votre premier agent fonctionnel en 5 minutes.

> ⚠️ Prérequis : Nim installé (voir chapitre 1 si besoin).

---

## Étape 1 : Installer nimagent (30 secondes)

```bash
git clone https://github.com/votre-repo/nimagent_lib.git
cd nimagent_lib
nimble install
```

Ou ajoutez à votre `mon_projet.nimble` :

```nim
requires "nimagent >= 0.1.0"
```

Puis :

```bash
nimble install -y
```

---

## Étape 2 : Créer un agent minimal (1 minute)

Créez un fichier `agent.nim` :

```nim
import nimagent
import asyncdispatch

proc main() {.async.} =
  let agent = initAgent(
    provider = newOllamaProvider(model = "llama3.2:3b"),
    systemPrompt = "Tu es un assistant concis."
  )

  let response = await agent.run("Quelle est la capitale de la France ?")
  echo "Réponse : ", response

waitFor main()
```

Compilez et exécutez :

```bash
nim c -r agent.nim
```

**Résultat attendu** :

```
Réponse : La capitale de la France est Paris.
```

> 💡 Si Ollama n'est pas installé, remplacez `newOllamaProvider` par `newOpenAIProvider(apiKey = "sk-...", model = "gpt-3.5-turbo")`.

---

## Étape 3 : Ajouter un outil (1 minute)

Créez un fichier `tools.nim` :

```nim
import nimagent
import nimagent/tools/registry

proc weather*(city: string): string {.llmTool.} =
  ## Retourne la météo simulée d'une ville
  result = "Il fait beau à " & city & ", 22°C."
```

Modifiez `agent.nim` :

```nim
import nimagent
import asyncdispatch
import tools          ## Votre fichier d'outils

proc main() {.async.} =
  let registry = newToolRegistry()
  registry.register(weather)

  let agent = initAgent(
    provider = newOllamaProvider(model = "llama3.2:3b"),
    systemPrompt = "Tu as accès à un outil météo. Utilise-le quand on te demande la météo."
  )
  agent.tools = registry

  let response = await agent.run("Quel temps fait-il à Lyon ?")
  echo "Réponse : ", response

waitFor main()
```

**Résultat attendu** :

```
Réponse : Il fait beau à Lyon, 22°C.
```

Le LLM a :
1. Compris que la question nécessitait l'outil `weather`
2. Généré un appel d'outil : `{"name": "weather", "arguments": "{\"city\": \"Lyon\"}"}`
3. Reçu le résultat
4. Répondu en langage naturel

---

## Étape 4 : Ajouter la mémoire (1 minute)

```nim
let agent = initAgent(
  provider = newOllamaProvider(model = "llama3.2:3b"),
  systemPrompt = "Tu te souviens de tout."
)
agent.tools = registry

# Conversation 1
var _ = await agent.run("Je m'appelle Alice.")

# Conversation 2 — l'agent se souvient !
let response = await agent.run("Comment je m'appelle ?")
echo response  ## "Tu t'appelles Alice."
```

La `MemoryHistory` conserve automatiquement les messages entre les appels.

---

## Étape 5 : Sauvegarder et restaurer (30 secondes)

```nim
# Sauvegarder la session
agent.memory.saveToDisk("session.json")

# Plus tard, dans un autre programme
let loaded = loadHistoryFromDisk("session.json")
let newAgent = initAgent(provider = ...)
newAgent.memory = loaded
let response = await newAgent.run("De quoi on parlait ?")
```

---

## Récapitulatif — Code complet

```nim
import nimagent
import nimagent/tools/registry
import asyncdispatch

## === Outils ===
proc weather*(city: string): string {.llmTool.} =
  "Il fait beau à " & city & ", 22°C."

proc calculator*(expression: string): string {.llmTool.} =
  ## Évalue une expression mathématique simple
  result = $eval(expression)

## === Agent ===
proc main() {.async.} =
  let registry = newToolRegistry()
  registry.register(weather)
  registry.register(calculator)

  let agent = initAgent(
    provider = newOllamaProvider(model = "llama3.2:3b"),
    systemPrompt = "Tu es un assistant polyvalent."
  )
  agent.tools = registry

  let response = await agent.run(
    "Quel temps fait-il à Paris ? Et combien fait 15 * 23 ?"
  )
  echo response

  agent.memory.saveToDisk("session.json")

waitFor main()
```

Compilez avec :

```bash
nim c -r agent.nim
```

---

## Prochaines étapes

| Objectif | Où aller |
|---|---|
| Comprendre le cycle ReAct en profondeur | Chapitre 10 |
| Ajouter des outils personnalisés | Chapitre 24–27 |
| Connecter un autre LLM (OpenAI, Claude, Gemini) | Chapitre 13–14, 54 |
| Ajouter la mémoire vectorielle (RAG) | Chapitre 16 |
| Créer un swarm multi-agents | Chapitre 28–31 |
| Sécuriser l'agent | Chapitre 26, 34–35 |
| Monitoring en production | Chapitre 38, 44, 46 |

---

*Ce chapitre est le porte d'entrée du manuel. Les chapitres 1–5 couvrent les prérequis Nim. Les chapitres 6–61 plongent dans chaque aspect de la bibliothèque.*

---

*Voir aussi : Chapitre 1 (Introduction à Nim), Chapitre 6 (Introduction à nimagent), Chapitre 61 (Quick Reference Card).*