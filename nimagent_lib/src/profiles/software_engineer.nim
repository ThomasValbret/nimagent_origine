## Modèle de profil découplé V3
## Factory pour créer un agent de type Software Engineer (Codeur)
## sans importer tout le SDK (Vision, etc.)

import ../agent
import ../tools/registry
import ../tools/builtin/workspace
import ../tools/builtin/shell
import ../prompts/roles/coder

proc newSoftwareEngineerAgent*(name: string, provider: LLMProvider, config: AgentConfig = defaultConfig()): Agent =
  ## Instancie en 1 ligne un agent de type Codeur Autonome (avec Shell et Workspace).
  var finalConfig = config
  finalConfig.errorGrounding = true
  
  result = newAgent(name, provider, config = finalConfig)
  
  result.allowedRuntimeConfigs = {cfgSecurity, cfgModel, cfgProvider}
  result.forceJson = false
  
  # Fusion du prompt fondamental du Swarm avec les contraintes d'outils du Top-Level Agent
  let basePrompt = makeCoderPrompt()
  let toolConstraints = """

## Workspace Protocol
Keep the workspace clean and adhere to the project's architecture."""

  result.setSystemPrompt(basePrompt & toolConstraints)
  
  # Enregistrement strict des outils nécessaires
  registerAllWorkspaceTools(result.tools)
  result.tools.register(workspaceShellTool(result))

  echo "========================================================="
  echo "💻 Agent initialisé (Profil V3: Software Engineer)"
  echo "========================================================="
