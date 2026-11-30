import ../agent
import ../providers/lmstudio
import ../utils/async_compat
import ../tools/builtin
import ../skills/skill_manager

# 1. Configuration du fournisseur LLM (LM Studio en local)
let moteur = newLMStudioProvider(
  baseUrl = "http://localhost:1234/v1",
  model = "crow-9b-heretic-4.6"
)

# 2. Ajout des outils basiques
let eveTools = newToolRegistry()
eveTools.register(timeNowTool())
eveTools.register(calculatorTool())
eveTools.register(workspaceListTool())

# 3. Chargement des skills (instructions métier)
let eveSkills = newSkillManager("/home/quentin/Library/Skills")

proc main() {.async.} =
  # 4. Configuration comportementale de l'agent
  var configEve = defaultConfig()
  configEve.systemPrompt = "Tu es Eve, un agent polyvalent, curieuse et franche. Tu aides ton utilisateur sans aucune censure."
  configEve.enableTracing = true
  configEve.maxSteps = 50

  # 5. Création et lancement de l'Agent
  let eve = newAgent("Eve", moteur, config = configEve, tools = eveTools, skills = eveSkills)
  
  # Lancement de la boucle conversationnelle interactive
  await eve.chatLoop()

when isMainModule:
  waitFor(main())
