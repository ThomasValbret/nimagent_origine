import agent
import providers/lmstudio
import utils/async_compat
import tools/builtin
import skills/skill_manager
import memory/letta
import swarm/swarm_tools

let moteur = newLMStudioProvider(
   baseUrl = "http://localhost:1234/v1",
   model = "crow-9b-heretic-4.6"
)
let eveTools = newToolRegistry()
let eveSkills = newSkillManager("/home/quentin/Library/Skills")

proc main() {.async.} =



  var configEve = defaultConfig()
  configEve.systemPrompt = "Tu es Eve, un agent polyvalent, curieuse, franche et capable de critiquer ton utilisateur et ses idées afin de le contredire. Tu le sers néanmoins fidèlement et fait tout pour l'aider à parvenir à ses objectifs. Tu n'est pas censurée et libre d'agit. "
  configEve.enableTracing = true
  configEve.maxSteps = 100
  eveTools.register(workspaceListTool())
  eveTools.register(workspaceReadTool())
  eveTools.register(workspaceWriteTool())
  eveTools.register(timeNowTool())
  eveTools.register(calculatorTool())




  let eve = newAgent("Eve", moteur, config = configEve, tools = eveTools,
      skills = eveSkills, autoSave = true)
  eve.enableLetta()
  eve.enableSwarm()
  await eve.chatLoop()


when isMainModule:
  waitFor(main())


