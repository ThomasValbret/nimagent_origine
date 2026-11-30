# Module implémentant l'architecture Letta (MemGPT)
# Permet à un agent de gérer lui-même sa propre mémoire (Core et Archival)
## en lui fournissant des outils d'auto-édition.

import ../utils/async_compat
import ../utils/json_compat
import ../runtime/errors
import ../runtime/trace
import std/[times, hashes]
import ./[basic_memory, vector]
import ../tools/registry
import ../providers/base

type
  LettaMemory* = ref object
    core*: MemoryHistory
    archival*: InMemoryStore
    llm*: LLMProvider
    archivalPath*: string

import ../agent

proc registerLettaTools*(registry: ToolRegistry, letta: LettaMemory)

proc newLettaMemory*(llm: LLMProvider, systemPrompt: string = "",
    archivalPath: string = "archives_letta.json",
    registry: ToolRegistry = nil): LettaMemory =
  # Initialise le système Letta en créant la mémoire de travail (Core) et le RAG (Archival)
  result = LettaMemory(
    core: newMemoryHistory(systemPrompt),
    archival: loadStoreFromDisk(archivalPath),
    llm: llm,
    archivalPath: archivalPath
  )
  if registry != nil:
    registerLettaTools(registry, result)

proc enableLetta*(agent: Agent, archivalPath: string = "archives_letta.json") =
  ## Forme banale pour activer l'architecture Letta sur un agent.
  ## Instancie le moteur Letta, remplace la mémoire de l'agent tout en conservant
  ## son historique, et lui injecte les outils d'auto-édition.
  let lettaMem = newLettaMemory(
    llm = agent.provider,
    systemPrompt = agent.config.systemPrompt,
    archivalPath = archivalPath,
    registry = agent.tools
  )
  
  # On conserve l'historique déjà existant de l'agent
  lettaMem.core.messages = agent.memory.messages
  
  # L'agent utilise désormais le Core Letta
  agent.memory = lettaMem.core

proc registerLettaTools*(registry: ToolRegistry, letta: LettaMemory) =
  # Enregistre les outils d'auto-édition dans le cerveau de l'agent.
  ## L'agent pourra appeler ces fonctions pour modifier sa propre mémoire centrale
  ## ou sauvegarder/chercher dans ses archives.
  ##
  ## Note : Les actions utilisent catchAsync pour garantir la compatibilité Chronos
  ## (les closures async dans Chronos nécessitent raises: [])

  registry.register(Tool(
    name: "core_memory_append",
    description: "Ajoute un fait essentiel sur l'utilisateur ou tes règles dans ta mémoire centrale persistante.",
    schema: %*{
      "type": "object",
      "properties": {
        "fait": {"type": "string"}
    },
    "required": ["fait"]
  },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
    # Wrapper pour compatibilité Chronos (raises: [])
    return await catchAsync("core_memory_append", proc(): Future[ToolResult] {.async.} =
      let fait = args["fait"].getStr()
      letta.core.systemPrompt &= "\nFait connu : " & fait
      return ToolResult(status: tsSuccess, data: "Mémoire centrale mise à jour.", metadata: nil)
    )
  ))

  registry.register(Tool(
    name: "archival_memory_insert",
    description: "Sauvegarde un document ou un long texte dans tes archives vectorielles infinies.",
    schema: %*{
      "type": "object",
      "properties": {
        "contenu": {"type": "string"}
    },
    "required": ["contenu"]
  },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
    # Wrapper pour compatibilité Chronos (raises: [])
    return await catchAsync("archival_memory_insert", proc(): Future[ToolResult] {.async.} =
      let contenu = args["contenu"].getStr()
      let vec = await safeGetEmbedding(letta.llm, contenu)
      # ID simple utilisant hash du contenu + timestamp string
      let docId = "doc_" & $hash(contenu) & "_" & $epochTime()
      let added = await safeAddDocument(letta.archival, Document(id: docId,
          content: contenu, embedding: vec))
      if not added:
        return ToolResult(status: tsError, data: "Erreur: impossible d'ajouter le document aux archives.", metadata: nil)
      let saved = await safeSaveToDisk(letta.archival, letta.archivalPath)
      if not saved:
        traceError("letta", "safeSaveToDisk failed for archival memory")
      return ToolResult(status: tsSuccess, data: "Information archivée de manière permanente.", metadata: nil)
    )
  ))

  registry.register(Tool(
    name: "archival_memory_search",
    description: "Cherche une information dans tes archives infinies en utilisant une requête sémantique.",
    schema: %*{
      "type": "object",
      "properties": {
        "requete": {"type": "string"}
    },
    "required": ["requete"]
  },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
    # Wrapper pour compatibilité Chronos (raises: [])
    return await catchAsync("archival_memory_search", proc(): Future[ToolResult] {.async.} =
      let requete = args["requete"].getStr()
      let vec = await safeGetEmbedding(letta.llm, requete)
      let resultats = await safeSearch(letta.archival, vec, topK = 1)
      if resultats.len > 0: return ToolResult(status: tsSuccess, data: "Archive trouvée : " & resultats[0].content, metadata: nil)
      return ToolResult(status: tsSuccess, data: "Aucune archive trouvée pour cette requête.", metadata: nil)
    )
  ))
