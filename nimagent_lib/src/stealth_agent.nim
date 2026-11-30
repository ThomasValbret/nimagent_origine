import std/[asyncdispatch, os, strutils, base64]
import ./agent
import ./agent_profiles
import ./providers/openai_compatible
import ./tools/registry

# Importation de nos outils OS Furtifs
import ./tools/builtin/computer_control

proc main() {.async.} =
  let apiKey = getEnv("OPENAI_API_KEY")
  if apiKey == "":
    echo "🛑 ERREUR : La variable d'environnement OPENAI_API_KEY n'est pas définie."
    echo "Lances le script avec : OPENAI_API_KEY='sk-...' nim c -r stealth_test.nim"
    quit(1)

  # Provider OpenAI avec le modèle multimodal économique et puissant
  let provider = newOpenAIProvider(apiKey, "gpt-5-mini")

  # L'agent est maintenant configuré via ses Profils et ses Modalités (addModality)
  var tools = newToolRegistry()

  var config = defaultConfig()
  config.maxSteps = 25 # On lui donne assez de marge pour faire plusieurs actions
  config.enableTracing = true
  config.autoSaveMemory = true # Mémoire de base persistante
  config.compactEvery = 5 # Pour éviter de saturer le disque avec les Base64 des screenshots

  # Instanciation
  var agent = newAgent("StealthWorker", provider, tools = tools,
      config = config, autoSave = true)


  # MAGIE : On le bride en profil purement visuel/OS
  agent.setupProfile(profileComputerVision)

  # On lui ajoute la vue ! (Gère automatiquement l'interception et l'envoi des screenshots)
  agent.addModality(modVision)


  await agent.chatLoop()

waitFor main()
