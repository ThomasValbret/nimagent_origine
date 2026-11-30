## nimagent - Unified Agent
## ========================
## The most capable ReAct agent engine for compiled LLM agents.
## Merges the public SDK agent with the DeepAgent engine into one.
##
## Features:
## - ReAct loop with tool calling
## - Runtime hooks (beforeInference, afterInference, beforeToolCall, afterToolCall, onError)
## - Automatic context compaction when context grows too large
## - Skill injection from SkillManager
## - M6 memory system integration (episodic, semantic, procedural, prospective)
## - Runtime tracing with multiple output targets (console + file)
## - Configurable limits (maxSteps, maxContextChars, enableTracing)

import ./utils/async_compat
import ./utils/json_compat
import ./messages
import ./providers/base
import ./providers/retrieval
import ./memory/basic_memory
import ./memory/backend
import ./tools/registry
import ./runtime/trace
import ./skills/skill_manager
import ./core/security
import ./utils/token_counter
import std/[tables, strutils, times]

import ./core/agent_control_types

export messages, base, retrieval, basic_memory, registry, agent_control_types

type
  AgentModality* = enum
    modText           ## Bilateral Text-to-Text (défaut)
    modVision         ## Bilateral Vision-to-Text & Text-to-Image
    modSound          ## Bilateral Sound-to-Text & Text-to-Sound
    modSoundToSound   ## Spécialisé pure audio
    modVisionToVision ## Spécialisé pure vidéo

  AgentConfig* = object
    maxSteps*: int
    maxContextTokens*: int ## If 0, auto-queries provider. Replaced maxContextChars.
    enableTracing*: bool
    compactEvery*: int    ## Compact context every N steps (0 = disabled)
    systemPrompt*: string ## Default system prompt
    compactThreshold*: float  ## Fraction of context limit to trigger compaction (0.0-1.0)
    keepCount*: int       ## Number of most recent messages to keep during compaction
    heartbeatMs*: int     ## Interval for background check (0 = disabled)
    autoSaveMemory*: bool ## Automatically save memory to disk after each run
    autoSavePath*: string ## Path for auto-saving memory
    autonomyEnabled*: bool ## Enable long-term autonomy (missions, context composer)
    errorGrounding*: bool  ## Force agent to fix tool errors before proceeding
    swarmEnabled*: bool    ## Enable sub-agent swarm delegation
    maxSubAgents*: int     ## Max sub-agents when swarmEnabled is true
    subAgentModel*: string ## Model used by sub-agents
    control*: ControlConfig ## Runtime control interface (CLI, socket, file)

  RuntimeHooks* = ref object
    beforeInference*: proc(agent: Agent, messages: seq[Message]): Future[bool] {.async.}
    afterInference*: proc(agent: Agent, response: Message): Future[void] {.async.}
    beforeToolCall*: proc(agent: Agent, toolName: string,
        args: JsonNode): Future[bool] {.async.}
    afterToolCall*: proc(agent: Agent, toolName: string,
        toolResult: ToolResult): Future[void] {.async.}
    onError*: proc(agent: Agent, error: ref Exception): Future[void] {.async.}
    onCycleEnd*: proc(agent: Agent, step: int, response: string): Future[void] {.async.}

    # Enriched hooks (mutable context / results)
    beforeInferenceEnriched*: proc(agent: Agent,
        messages: seq[Message]): Future[seq[Message]] {.async.}
    afterInferenceEnriched*: proc(agent: Agent,
        response: ref Message): Future[void] {.async.}
    afterToolCallEnriched*: proc(agent: Agent, toolName: string,
        result: ref ToolResult): Future[void] {.async.}

  ConfigFeature* = enum
    cfgSecurity, ## Permet de modifier le SecurityLevel (secNone, secStandard, etc.)
    cfgModel,    ## Permet de changer le modèle cible (gpt-4o, etc.)
    cfgVision,   ## Permet d'activer/désactiver la vision
    cfgProvider, ## Permet de changer la BaseURL ou l'API Key
    cfgHeartbeat ## Permet de modifier l'intervalle de heartbeat

  Agent* = ref object
    name*: string
    config*: AgentConfig
    provider*: LLMProvider
    memory*: MemoryHistory
    tools*: ToolRegistry
    hooks*: RuntimeHooks
    skills*: SkillManager
    modalities*: set[AgentModality]
    securityLevel*: SecurityLevel
    toolSecurity*: Table[string, SecurityLevel]
    allowedRuntimeConfigs*: set[ConfigFeature] ## Granularité post-compilation
    tokenCounter*: TokenCounter ## Optional pluggable token counter
    retrievalEngine*: EmbeddingProvider ## Optional pluggable RAG/embedding backend
    forceJson*: bool
    responseSchema*: JsonNode
    consecutiveErrors*: int

proc defaultConfig*(): AgentConfig =
  AgentConfig(
    maxSteps: 10,
    maxContextTokens: 0, ## 0 means auto-discover
    enableTracing: true,
    compactEvery: 10,
    systemPrompt: "You are a helpful AI assistant.",
    compactThreshold: 0.8,
    keepCount: 12,
    heartbeatMs: 0, # Disabled by default
    autoSaveMemory: false,
    autoSavePath: "agent_memory.json",
    autonomyEnabled: false,
    errorGrounding: true,
    swarmEnabled: false,
    maxSubAgents: 3,
    subAgentModel: "gpt-4o-mini",
    control: defaultControlConfig()
  )

proc defaultHooks*(): RuntimeHooks =
  RuntimeHooks(
    beforeInference: nil,
    afterInference: nil,
    beforeToolCall: nil,
    afterToolCall: nil,
    onError: nil,
    onCycleEnd: nil,
    beforeInferenceEnriched: nil,
    afterInferenceEnriched: nil,
    afterToolCallEnriched: nil
  )

proc newAgent*(
  name: string,
  provider: LLMProvider,
  memory: MemoryHistory = nil,
  tools: ToolRegistry = nil,
  config: AgentConfig = defaultConfig(),
  hooks: RuntimeHooks = nil,
  skills: SkillManager = nil,
  forceJson: bool = false,
  autoSave: bool = false,
  memoryBackend: MemoryBackend = nil
): Agent =
  ## Creates a new Agent with full configuration.
  ## If autoSave is true, it automatically loads and saves memory to <name>_memory.json.
  ## If memoryBackend is set, it is attached to the agent's memory for persistence.
  var finalConfig = config
  if autoSave:
    finalConfig.autoSaveMemory = true
    if finalConfig.autoSavePath == "agent_memory.json":
      finalConfig.autoSavePath = name & "_memory.json"

  let mem = if memory != nil:
              memory
            elif finalConfig.autoSaveMemory:
              let loaded = loadHistoryFromDisk(finalConfig.autoSavePath)
              loaded.systemPrompt = finalConfig.systemPrompt
              loaded
            else:
              newMemoryHistory(finalConfig.systemPrompt)

  if memoryBackend != nil:
    mem.backend = memoryBackend
    if finalConfig.autoSaveMemory:
      let data = memoryBackend.loadMessages(name)
      if data.kind != JNull and data.hasKey("systemPrompt"):
        mem.systemPrompt = data["systemPrompt"].getStr
        mem.maxTokensOrMessages = data["maxTokensOrMessages"].getInt
        # messages are loaded by the backend or kept empty

  let sk = if skills != nil: skills else: newSkillManager()
  sk.loadSkills() # cache skills at startup, avoids disk I/O in the hot loop

  Agent(
    name: name,
    provider: provider,
    memory: mem,
    tools: if tools != nil: tools else: newToolRegistry(),
    config: finalConfig,
    hooks: if hooks != nil: hooks else: defaultHooks(),
    skills: sk,
    forceJson: forceJson,
    modalities: {modText},
    securityLevel: secNone,
    toolSecurity: initTable[string, SecurityLevel]()
  )

proc applyRuntimeConfig*(agent: Agent, config: JsonNode) =
  ## Applique dynamiquement une configuration SEULEMENT pour les features autorisées.

  if config.hasKey("securityLevel") and cfgSecurity in
      agent.allowedRuntimeConfigs:
    let levelStr = config["securityLevel"].getStr()
    agent.securityLevel = case levelStr:
      of "secNone": secNone
      of "secStandard": secStandard
      of "secCognitif": secCognitif
      of "secAlways": secAlways
      else: agent.securityLevel
    echo "⚙️ [CONFIG] Niveau de sécurité mis à jour : ",
        $agent.securityLevel
  elif config.hasKey("securityLevel"):
    echo "⚠️ [CONFIG] Modification de sécurité IGNORÉE (Feature verrouillée à la compilation)"

  if config.hasKey("enableVision") and cfgVision in agent.allowedRuntimeConfigs:
    let vision = config["enableVision"].getBool()
    if vision: agent.modalities.incl(modVision)
    else: agent.modalities.excl(modVision)
    echo "⚙️ [CONFIG] Modalité Vision mise à jour."
  elif config.hasKey("enableVision"):
    echo "⚠️ [CONFIG] Modification Vision IGNORÉE (Feature verrouillée)"

  if config.hasKey("model") and cfgModel in agent.allowedRuntimeConfigs:
    let newModel = config["model"].getStr()
    if not agent.provider.isNil:
      agent.provider.setModel(newModel)
    echo "⚙️ [CONFIG] Modèle mis à jour : ", newModel
  elif config.hasKey("model"):
    echo "⚠️ [CONFIG] Modification du Modèle IGNORÉE (Feature verrouillée)"

  if config.hasKey("heartbeatMs") and cfgHeartbeat in agent.allowedRuntimeConfigs:
    agent.config.heartbeatMs = config["heartbeatMs"].getInt()
    echo "⚙️ [CONFIG] Heartbeat mis à jour : ", agent.config.heartbeatMs, "ms"
  elif config.hasKey("heartbeatMs"):
    echo "⚠️ [CONFIG] Modification du Heartbeat IGNORÉE (Feature verrouillée)"

  if config.hasKey("provider") and cfgProvider in agent.allowedRuntimeConfigs:
    let providerConfig = config["provider"]
    if providerConfig.hasKey("baseUrl"):
      let url = providerConfig["baseUrl"].getStr()
      agent.provider.setBaseUrl(url)
      echo "⚙️ [CONFIG] Provider baseUrl updated: ", url
    if providerConfig.hasKey("apiKey"):
      let key = providerConfig["apiKey"].getStr()
      agent.provider.setApiKey(key)
      echo "⚙️ [CONFIG] Provider apiKey updated."
    if providerConfig.hasKey("model"):
      let model = providerConfig["model"].getStr()
      agent.provider.setModel(model)
      echo "⚙️ [CONFIG] Provider model updated: ", model
  elif config.hasKey("provider"):
    echo "⚠️ [CONFIG] Provider modification IGNORED (Feature locked at compilation)"

proc setSystemPrompt*(agent: Agent, prompt: string) =
  ## Updates the agent's system prompt.
  agent.memory.systemPrompt = prompt
  agent.config.systemPrompt = prompt

proc countTokens*(agent: Agent, text: string): int =
  ## Counts tokens using the agent's configured counter (or provider fallback).
  if agent.tokenCounter != nil:
    return agent.tokenCounter.count(agent.provider, text).tokens
  return agent.provider.countTokens(text)

proc shareCounter*(source, target: var Agent) =
  ## Shares a token counter between two agents (swarm pattern).
  ## Ensures consistent token accounting across a multi-agent graph.
  target.tokenCounter = source.tokenCounter

proc setRetrievalEngine*(agent: Agent, engine: EmbeddingProvider) =
  ## Attaches or swaps the agent's retrieval/embedding backend.
  ## The engine can be reassigned at runtime (e.g., LLM → Local → Hybrid).
  agent.retrievalEngine = engine

proc compactContext*(agent: Agent): Future[void] {.async.} =
  ## Context compaction: summarizes old messages when context grows too large.
  ## Keeps the latest `keepCount` messages intact and summarizes the rest.
  var totalTokens = 0
  for m in agent.memory.messages:
    totalTokens += agent.countTokens(m.content)
    for tc in m.toolCalls:
      totalTokens += agent.countTokens(tc.name)
      totalTokens += agent.countTokens(tc.arguments)

  var limit = agent.config.maxContextTokens
  if limit <= 0:
    # Query the provider dynamically and cache the result
    limit = await agent.provider.getMaxContextTokens()
    agent.config.maxContextTokens = limit

  # We compress when we reach 80% of the model's actual capacity
  let threshold = int(float(limit) * agent.config.compactThreshold)

  if totalTokens < threshold:
    return

  traceInfo(agent.name, "Context near limit (" & $totalTokens & "/" & $limit & " tokens). Starting compaction...")

  var actualKeepCount = agent.config.keepCount
  if agent.memory.messages.len <= actualKeepCount + 1:
    return

  # Adjust actualKeepCount to avoid breaking Assistant -> Tool call chains
  while actualKeepCount < agent.memory.messages.len:
    let oldestKept = agent.memory.messages[^actualKeepCount]
    if oldestKept.role == Tool:
      actualKeepCount += 1
    elif oldestKept.role == Assistant and oldestKept.toolCalls.len > 0:
      break
    else:
      break

  if agent.memory.messages.len <= actualKeepCount + 1:
    return

  let toSummarize = agent.memory.messages[0 .. ^(actualKeepCount + 1)]
  let summaryContext = @[Message(role: System,
      content: "Summarize very briefly the key points of this conversation for future memory.")] & toSummarize

  try:
    let summary = await agent.provider.generate(summaryContext)
    var newMessages: seq[Message] = @[]
    newMessages.add(Message(role: System, content: "[SUMMARY] " &
        summary.content))
    newMessages &= agent.memory.messages[^actualKeepCount .. ^1]
    agent.memory.messages = newMessages
    traceAction(agent.name, "Compaction completed")
  except:
    traceError(agent.name, "Compaction failed: " & getCurrentExceptionMsg())

proc run*(agent: Agent, prompt: string): Future[string] {.async.} =
  ## Execute a full agent cycle (ReAct loop).
  ## 1. Add user message to memory
  ## 2. Loop: build context → LLM inference → tool calls or final response
  ## 3. Compact context periodically
  ## 4. Return final text response
  traceInfo("User", prompt)
  traceAgent(agent.name, "New task", prompt)

  # Inject active skills into context (already cached at agent creation)
  let skillPrompt = agent.skills.getSkillPrompt()

  # Add user message
  agent.memory.addMessage(Message(role: User, content: prompt))

  # Check context limits at the start of each task to prevent cross-turn infinite growth
  await agent.compactContext()

  var isDone = false
  var steps = 0
  var finalResponse = ""

  while not isDone and (agent.config.maxSteps <= 0 or steps <
      agent.config.maxSteps):
    steps += 1

    # Periodic compaction
    if agent.config.compactEvery > 0 and steps mod agent.config.compactEvery == 0:
      await agent.compactContext()

    var context = agent.memory.buildContext(ragContext = skillPrompt)
    let toolsSchema = if agent.tools != nil and agent.tools.tools.len > 0:
                        agent.tools.getToolsSchema()
                      else:
                        nil

    # Hook enriched: beforeInferenceEnriched (mutable context injection)
    if agent.hooks.beforeInferenceEnriched != nil:
      context = await agent.hooks.beforeInferenceEnriched(agent, context)
      if context.len == 0:
        traceInfo(agent.name, "Inference blocked by enriched hook (empty context)")
        break

    # Hook: beforeInference
    if agent.hooks.beforeInference != nil:
      let shouldContinue = await agent.hooks.beforeInference(agent, context)
      if not shouldContinue:
        traceInfo(agent.name, "Inference blocked by hook")
        break

    # LLM Call
    var response = new(Message)
    try:
      response[] = await agent.provider.generate(
        context,
        toolsSchema = toolsSchema,
        forceJson = agent.forceJson,
        responseSchema = agent.responseSchema
      )
    except CatchableError as e:
      traceError(agent.name, "LLM Error: " & e.msg)
      if agent.hooks.onError != nil:
        await agent.hooks.onError(agent, e)
      return "Error: " & e.msg

    # Hook enriched: afterInferenceEnriched (mutable response)
    if agent.hooks.afterInferenceEnriched != nil:
      let respRef = new(Message)
      respRef[] = response[]
      await agent.hooks.afterInferenceEnriched(agent, respRef)
      response[] = respRef[]

    # Hook: afterInference
    if agent.hooks.afterInference != nil:
      await agent.hooks.afterInference(agent, response[])

    # Trace response
    var traceContent = response.content
    for tc in response.toolCalls:
      traceContent &= "\n\nTool: " & tc.name & " Args: " & tc.arguments
    traceAgent(agent.name, "LLM Response (step " & $steps & ")", traceContent)

    if response.toolCalls.len > 0:
      # Tool calling phase
      agent.memory.addMessage(response[])

      for tc in response.toolCalls:
        # Hook: beforeToolCall
        if agent.hooks.beforeToolCall != nil:
          var argsNode = newJObject()
          try:
            if tc.arguments.len > 0:
              argsNode = parseJson(tc.arguments)
          except Exception as e:
            traceError(agent.name, "Invalid tool JSON from LLM: " & e.msg)

          let shouldCall = await agent.hooks.beforeToolCall(agent, tc.name, argsNode)
          if not shouldCall:
            traceInfo(agent.name, "Tool call blocked by hook: " & tc.name)
            agent.memory.addMessage(Message(
              role: Tool,
              content: "Error: Tool call blocked by system security policy or hook.",
              toolCallId: tc.id
            ))
            continue

        traceAction(agent.name, "Tool call: " & tc.name)
        var toolRes = await agent.tools.callTool(tc.name, tc.arguments)
        var resultStr = toolRes.data

        # Hook enriched: afterToolCallEnriched (mutable result)
        if agent.hooks.afterToolCallEnriched != nil:
          let resultRef = new(ToolResult)
          resultRef[] = toolRes
          await agent.hooks.afterToolCallEnriched(agent, tc.name, resultRef)
          toolRes = resultRef[]
          resultStr = toolRes.data

        # Backend action logging (idempotence + traceability)
        if agent.memory.backend != nil:
          agent.memory.backend.logAction(AgentActionRecord(
            timestamp: epochTime(),
            tool: tc.name,
            target: "",
            args: tc.arguments,
            result: resultStr,
            objective: ""
          ))

        # Hook: afterToolCall
        if agent.hooks.afterToolCall != nil:
          await agent.hooks.afterToolCall(agent, tc.name, toolRes)

        var finalResult = resultStr
        let isError = toolRes.status == tsError or finalResult.startsWith("Error:")
        if isError:
          agent.consecutiveErrors += 1
          if toolRes.status == tsError and not finalResult.startsWith("Error:"):
            finalResult = "Error: " & finalResult # Ensure LLM sees the error prefix
        else:
          agent.consecutiveErrors = 0
          
        if agent.config.errorGrounding and isError:
          if agent.consecutiveErrors >= 3:
            finalResult &= "\n\n[CIRCUIT BREAKER]: You have failed 3 times in a row. You MUST stop trying the same approach. Ask the user for help, or use a different strategy."
            traceAction(agent.name, "Circuit Breaker injected for " & tc.name)
          else:
            finalResult &= "\n\n[SYSTEM CONSTRAINT]: The tool execution failed. You MUST analyze the error above and execute a tool to fix it. Do NOT move to the next step, apologize, or conclude the task until this specific error is resolved."
            traceAction(agent.name, "Error Grounding constraint injected for " & tc.name)

        agent.memory.addMessage(Message(
          role: Tool,
          content: finalResult,
          toolCallId: tc.id
        ))
    else:
      # Final response
      agent.memory.addMessage(response[])
      finalResponse = response.content
      isDone = true

    # Hook: onCycleEnd
    if agent.hooks.onCycleEnd != nil:
      await agent.hooks.onCycleEnd(agent, steps, finalResponse)

  if agent.config.maxSteps > 0 and steps >= agent.config.maxSteps:
    finalResponse = "[Limit reached after " & $steps & " steps] " & finalResponse

  if agent.config.autoSaveMemory:
    agent.memory.saveToDisk(agent.config.autoSavePath)

  traceInfo(agent.name, finalResponse)
  return finalResponse

proc chat*(agent: Agent, prompt: string): Future[string] {.async.} =
  ## Alias for `run` — conversational interface.
  return await agent.run(prompt)

proc chatLoop*(agent: Agent) {.async.} =
  ## Starts an interactive CLI loop with the user.
  echo "--- " & agent.name & " est en ligne. Tape 'quit' ou 'exit' pour quitter. ---"
  while true:
    stdout.write("\nUser : ")
    let userInput = stdin.readLine()
    if userInput.strip().toLowerAscii() in ["quit", "exit"]:
      echo "Déconnexion."
      break

    let response = await agent.chat(userInput)
    echo "\n" & agent.name & " : ", response
