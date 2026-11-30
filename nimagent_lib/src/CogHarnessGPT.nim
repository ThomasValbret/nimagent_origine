## Exemple : Agent Minimum Viable avec NimAgent
## - Parle avec un LLM (Ollama par défaut, ou OpenAI)
## - Mémoire persistante automatique
## - Outils Système (Workspace, Calculator, Time)

import std/[asyncdispatch, os, strutils]
import nimagent

proc main() {.async.} =
  echo "=> Initialisation de l'Agent (Sans Harnais)..."

  # 1. Configuration du LLM (Provider)
  # Par défaut j'ai mis Ollama (très rapide à tester en local).
  # Pour GPT-4 : newOpenAIProvider(model = "gpt-4o", apiKey = "SK-...", baseUrl = "https://api.openai.com/v1")
  let provider = newOllamaProvider(model = "llama3")

  # 2. Registre d'outils (Ajout des outils intégrés au SDK)
  let tools = newToolRegistry()
  tools.register(workspaceReadTool())
  tools.register(workspaceWriteTool())
  tools.register(workspaceListTool())
  tools.register(calculatorTool())
  tools.register(timeNowTool())

  # 3. Création de l'Agent
  var agent = newAgent(
    name = "CogAgent",
    provider = provider,
    tools = tools,
    autoSave = true # Active la mémoire persistante sur disque (CogAgent_memory.json)
  )

  # 4. Boucle de discussion continue (REPL intégré)
  await agent.chatLoop()

when isMainModule:
  waitFor main()
