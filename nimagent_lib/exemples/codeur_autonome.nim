## Codeur Autonome — Exemple complet
## =================================
## Agent codeur semi-autonome avec interface chat interactive.
##
## Compilation:
##   nim c -d:release exemples/codeur_autonome.nim
##
## Execution:
##   ./exemples/codeur_autonome
##
## Usage:
##   mission:implémente un serveur HTTP en Nim
##   pause
##   resume
##   status
##   stop
##   <message normal>  → chat avec l'agent

import std/asyncdispatch
import ../src/agent
import ../src/providers/lmstudio
import ../src/tools/registry
import ../src/tools/builtin/[echo, calculator, time, workspace, web_search, ocr, doc_reader]
import ../src/autonomous_harness/autonomy_engine
import ../src/autonomous_harness/threading_chat
import ../src/contextual_safety_runtime/runtime/interaction

proc main() =
  echo "=== Codeur Autonome ==="
  echo ""
  let provider = newLMStudioProvider(baseUrl = "http://localhost:1234/v1",
      model = "qwen2.5-coder-7b-instruct-heretic-i1")
  # --- Configuration du provider ---


  # --- Création de l'agent ---
  var config = defaultConfig()
  config.systemPrompt = """Tu es un développeur Nim senior. Tu écris du code propre,
testé et documenté. Tu utilises les outils workspace pour lire et écrire des fichiers.
Tu poses des questions si les besoins sont ambigus."""
  config.maxSteps = 15
  config.autoSaveMemory = true

  let agent = newAgent(
    name = "Codeur",
    provider = provider,
    config = config
  )

  # --- Configuration du workspace (sans fichier) ---
  setWorkspaceRoot("./workspace_codeur")
  echo "✓ Workspace configure: " & getWorkspaceRoot()

  # --- Enregistrement des outils ---
  agent.tools.register(echoTool())
  agent.tools.register(calculatorTool())
  agent.tools.register(timeNowTool())
  agent.tools.register(workspaceListTool())
  agent.tools.register(workspaceReadTool())
  agent.tools.register(workspaceWriteTool())
  agent.tools.register(searchWebTool())
  agent.tools.register(fetchWebPageTool())
  agent.tools.register(runOcrTool())
  agent.tools.register(readAnyDocumentTool())

  echo "✓ Agent Codeur initialisé (modèle: llama3.1)"
  echo "✓ Outils enregistrés: echo, calculator, workspace, web, ocr, doc..."
  echo ""

  # --- Configuration du mode chat autonome ---
  let autoConfig = ThreadingChatConfig(
    autonomyConfig: AutonomyConfig(
      missionPersistPath: "coder_missions.json",
      contextMaxTokens: 8192,
      enableIntrospection: true,
      cycleDelayMs: 2000,
      maxConsecutiveFailures: 3,
      enableMissionPersistence: true,
      enableContextComposition: true,
      autoDecompose: true,
      stepsPerCycle: 1
    ),
    interactionLevel: ilCompact,
    agentName: "Codeur",
    prompt: "codeur> "
  )

  # --- Interface personnalisée (optionnel) ---
  let ui = newInteraction(
    level = ilCompact,
    style = isAnsi,
    showTimestamp = false,
    agentName = "Codeur"
  )

  echo "--- Commandes disponibles ---"
  echo "  mission:<objectif>   Ajouter une mission de codage"
  echo "  pause / resume      Contrôler l'autonomie"
  echo "  status              Voir le statut courant"
  echo "  stop / quit         Arrêter"
  echo "  <message>           Discuter avec l'agent"
  echo ""

  # --- Lancement ---
  try:
    waitFor agent.startThreadingChat(autoConfig, ui)
  except CatchableError as e:
    echo "Erreur: ", e.msg

  echo ""
  echo "=== Codeur Autonome arrêté ==="

when isMainModule:
  main()
