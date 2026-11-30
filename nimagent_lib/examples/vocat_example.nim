import ../agent
import ../providers/lmstudio
import ../utils/async_compat
import ../tools/builtin

# L'agent vocal aura besoin de `espeak` ou d'un moteur TTS local.
# Sur Debian: sudo apt-get install espeak

let moteur = newLMStudioProvider(
  baseUrl = "http://localhost:1234/v1",
  model = "crow-9b-heretic-4.6"
)

# On enregistre notre tout nouveau composant vocal
let vocaTools = newToolRegistry()
vocaTools.register(speakTool())
vocaTools.register(timeNowTool())

proc main() {.async.} =
  var config = defaultConfig()
  config.systemPrompt = "Tu es Vocat, un assistant vocal. Tu ne dois donner aucune réponse textuelle. À CHAQUE FOIS que tu veux dire quelque chose à l'utilisateur, tu DOIS obligatoirement appeler l'outil 'speak' en lui donnant ton texte. Sois concis pour que la voix ne soit pas trop longue à lire."
  
  # On assigne la modalité Sound (architecture)
  config.maxSteps = 50

  let vocat = newAgent("Vocat", moteur, config = config, tools = vocaTools)
  
  echo "--- Vocat est en ligne. Posez votre question (texte) et il vous répondra à voix haute ---"
  await vocat.chatLoop()

when isMainModule:
  waitFor(main())
