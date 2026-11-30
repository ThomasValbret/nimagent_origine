## Profiles d'Agents
## Ce module permet d'appliquer automatiquement des configurations spécifiques (Prompts, 
## Silence, Harnais) en fonction du rôle de l'Agent, pour éviter la surcharge de contexte.

import ./agent
import ./harness/integration
import ./harness/action_validator
import ./tools/registry
import ./tools/builtin/computer_control
import ./tools/builtin/workspace
import ./tools/builtin/time
import ./tools/builtin/calculator
import ./cognitive/reflection
import ./cognitive/security_check
import ./core/security
import ./swarm/swarm_tools
import std/[strutils, base64, os, asyncdispatch, json, tables]

type
  AgentProfile* = enum
    profileComputerVision ## Mode Silencieux, Automation OS pure (pas de Harnais lourd).
    profileChatMail ## Personnalité forte, conversationnel.
    profileDeepAgent ## Agent autonome complexe (Réflexion, Sub-Agents, MLT, sans Harnais).

proc addModality*(agent: Agent, modality: AgentModality) =
  ## Ajoute une modalité sensorielle à l'agent (ex: Vision) sans écraser le reste.
  agent.modalities.incl(modality)

  case modality:
  of modVision:
    # L'outil de capture est lié à la modalité vision
    agent.tools.register(take_screenshotTool())

    # Encapsulation des hooks de vision
    # L'API OpenAI exige que les messages `Tool` suivent immédiatement le message `Assistant`
    var pendingImages: seq[string] = @[]

    let oldAfter = agent.hooks.afterToolCall
    agent.hooks.afterToolCall = proc(a: Agent, toolName: string,
        toolResult: string): Future[void] {.async.} =
      if oldAfter != nil:
        await oldAfter(a, toolName, toolResult)
      if toolName == "take_screenshot" and fileExists(toolResult):
        let b64 = encode(readFile(toolResult))
        pendingImages.add(b64)

    let oldCycleEnd = agent.hooks.onCycleEnd
    agent.hooks.onCycleEnd = proc(a: Agent, steps: int,
        response: string): Future[void] {.async.} =
      if oldCycleEnd != nil:
        await oldCycleEnd(a, steps, response)
      if pendingImages.len > 0:
        a.memory.addMessage(Message(
          role: User,
          content: "Voici ce que tu vois à l'écran :",
          images: pendingImages
        ))
        pendingImages = @[]
  else:
    discard


proc enableSecurity*(agent: Agent, level: SecurityLevel = secStandard) =
  ## Active la validation de sécurité avec différents niveaux de granularité.
  agent.securityLevel = level
  let gv = initGenericValidator()

  let oldBefore = agent.hooks.beforeToolCall
  agent.hooks.beforeToolCall = proc(a: Agent, toolName: string,
      args: JsonNode): Future[bool] {.async.} =
    if a.securityLevel == secNone: return true

    # 1. Hook existant
    if oldBefore != nil:
      let allowed = await oldBefore(a, toolName, args)
      if not allowed: return false

    # 2. Validation technique (core/security)
    let validation = gv.validateParameters(args)
    if not validation.isValid:
      echo "🛡️ [SÉCURITÉ] Bloqué : " & validation.reason
      return false

    # 3. Niveau de sécurité effectif
    var effectiveLevel = a.securityLevel
    if a.toolSecurity.hasKey(toolName):
      effectiveLevel = a.toolSecurity[toolName]

    # 4. Mode Cognitif (Réflexion avant action)
    if effectiveLevel == secCognitif:
      let isOk = await runCognitifCheck(a, toolName, args)
      if not isOk: return false

    # 5. HITL (Validation Humaine)
    let needsHitl = (effectiveLevel == secAlways) or
                    (effectiveLevel == secStandard and isDangerousAction(
                        toolName)) or
                    (effectiveLevel == secCognitif and isDangerousAction(toolName))

    if needsHitl:
      echo "\n⚠️  [HITL] Autoriser l'action : ", toolName, " (", $args, ")"
      stdout.write "   Confirmer ? (y/N) : "
      stdout.flushFile()
      if stdin.readLine().toLowerAscii() != "y":
        return false

    return true

proc setupProfile*(agent: Agent, profile: AgentProfile) =
  ## Applique la configuration automatique selon le profil choisi.
  # Par défaut, on active la sécurité standard sur tous les profils
  agent.enableSecurity(secStandard)

  case profile:
  of profileComputerVision:
    # Automation OS pure : on ne permet que le changement de modèle à posteriori
    agent.allowedRuntimeConfigs = {cfgModel}

    agent.forceJson = true
    agent.setSystemPrompt("""You are an advanced Computer Vision Operator.
Your ONLY goal is to automate the user's computer via tools (mouse, keyboard, screenshot).
CRITICAL RULES:
1. DO NOT write conversational text or reasoning.
2. ONLY output JSON tool calls.
3. Be silent, precise, and fast.
4. Analyze the screenshot, execute the tool, and wait for the next frame.""")
    # ⚠️ On N'ACTIVE PAS le harnais (enableHarness) pour ce profil !
    # Cela évite de charger les 7395 tokens de contexte cognitif.

    # Enregistrement automatique de la suite d'outils OS (Textuels/OCR)
    agent.tools.register(mouse_clickTool())
    agent.tools.register(mouse_scrollTool())
    agent.tools.register(mouse_dragTool())
    agent.tools.register(keyboard_typeTool())
    agent.tools.register(keyboard_keyTool())
    agent.tools.register(window_focusTool())
    agent.tools.register(get_mouse_positionTool())
    agent.tools.register(enable_stealthTool())
    agent.tools.register(click_text_on_screenTool())
    agent.tools.register(scrape_screen_textTool())

    echo "========================================================="
    echo "🥷 Agent initialisé (Profil: Computer Vision)"
    echo "========================================================="
    echo "Essayez par exemple de lui dire :"
    echo " > 'Prend une capture d'écran, cherche l'icône du navigateur Firefox et clique dessus.'"
    echo " > 'Va sur le bureau, ouvre un terminal et tape ls'"
    echo "⚠️  ATTENTION : Évitez de bouger votre souris physique pendant qu'il clique !"
    echo "=========================================================\n"

  of profileChatMail:
    # Assistant personnel : plus de liberté post-compilation
    agent.allowedRuntimeConfigs = {cfgSecurity, cfgModel, cfgVision, cfgProvider}

    agent.forceJson = false
    agent.setSystemPrompt("""You are a sharp, witty, and highly capable personal assistant.
Your communication style is eloquent, slightly poetic, but direct and highly effective.
When writing emails or chatting, infuse your personality. Never be boring.
You have access to tools, but your primary interface is natural language.""")

    # Outils pour la gestion de documents et le temps
    agent.tools.register(workspaceListTool())
    agent.tools.register(workspaceReadTool())
    agent.tools.register(timeNowTool())
    # On active le harnais pour qu'Eve ait de la mémoire à long terme
    enableHarness(agent)

  of profileDeepAgent:
    # Le Deep Agent a une liste blanche de config modifiable à posteriori
    agent.allowedRuntimeConfigs = {cfgSecurity, cfgHeartbeat, cfgProvider}
    
    agent.setSystemPrompt("""You are a Deep Agent, an autonomous entity capable of high-level reasoning and coordination.
Your primary directive is to achieve your goals by any means necessary within the safety boundaries.
You can spawn sub-agents to parallelize tasks.
You must use your reflection capability to analyze your own steps and improve your strategy.
Maintain a high-level view of the mission while delegating technical details.""")

    # 1. Capacité de Réflexion (Hook Inférence)
    let oldBeforeInference = agent.hooks.beforeInference
    agent.hooks.beforeInference = proc(a: Agent, messages: seq[
        Message]): Future[bool] {.async.} =
      echo "🧠 [REFLECTION] Analyse du contexte avant action..."
      # On peut ici injecter une étape de réflexion asynchrone si nécessaire
      if oldBeforeInference != nil:
        return await oldBeforeInference(a, messages)
      return true

    # 2. Capacité de Sécurité Cognitive (Hook ToolCall)
    agent.hooks.beforeToolCall = proc(a: Agent, toolName: string,
        args: JsonNode): Future[bool] {.async.} =
      echo "🛡️ [SECURITY] Analyse cognitive de l'outil : ", toolName
      return await runCognitifCheck(a, toolName,
          args) # Utilisation du module cognitive/security_check

    # 3. Outils de base pour un Deep Agent
    agent.tools.register(workspaceListTool())
    agent.tools.register(workspaceReadTool())
    agent.tools.register(timeNowTool())
    # Activation du Swarm (Délégation, Sous-agents, Mémoire partagée)
    agent.enableSwarm()
