## Router LLM Provider
## ===================
## Allows routing requests to different LLM providers based on the task (Tool calling, 
## Cognitive Security, Fallback, etc.) within a single Agent.

import std/[tables, asyncdispatch, json, strutils]
import ./base
import ../messages

type
  LLMRole* = enum
    rMain,        ## Tâches générales (Conversation, Réflexion principale)
    rFallback,    ## En cas d'échec du Main ou des autres rôles
    rTool,        ## Spécifique quand toolsSchema est présent (ex: appel d'outils)
    rSecurity,    ## Spécifique au superviseur cognitif (secCognitif)
    rCognitive    ## Spécifique aux tâches de fond (résumés de mémoire, etc.)

  RouterLLMProvider* = ref object of LLMProvider
    providers*: Table[LLMRole, LLMProvider]
    activeRole*: LLMRole
    fallbackEnabled*: bool

proc newRouterLLMProvider*(mainProvider: LLMProvider): RouterLLMProvider =
  ## Crée un routeur avec le provider principal par défaut.
  result = RouterLLMProvider(
    providers: initTable[LLMRole, LLMProvider](),
    activeRole: rMain,
    fallbackEnabled: true,
    alive: true
  )
  result.providers[rMain] = mainProvider

proc addRole*(router: RouterLLMProvider, role: LLMRole, provider: LLMProvider) =
  ## Assigne un provider spécifique à un rôle.
  router.providers[role] = provider

proc getTargetProvider*(router: RouterLLMProvider, messages: seq[Message], toolsSchema: JsonNode): (LLMRole, LLMProvider) =
  var targetRole = rMain
  
  # 1. Routing Explicite (si défini manuellement par l'agent avant l'appel)
  if router.activeRole != rMain and router.providers.hasKey(router.activeRole):
    targetRole = router.activeRole
  else:
    # 2. Routing Heuristique basé sur le contexte
    if toolsSchema != nil and router.providers.hasKey(rTool):
      targetRole = rTool
    elif messages.len > 0 and messages[0].role == System:
      let sysPrompt = messages[0].content.toLowerAscii()
      if "superviseur de sécurité" in sysPrompt and router.providers.hasKey(rSecurity):
        targetRole = rSecurity
      elif ("réflexion" in sysPrompt or "résumé" in sysPrompt or "mémoire" in sysPrompt) and router.providers.hasKey(rCognitive):
        targetRole = rCognitive

  # Si le rôle ciblé n'existe pas, on retombe sur rMain
  if not router.providers.hasKey(targetRole):
    targetRole = rMain
    
  return (targetRole, router.providers[targetRole])

method generate*(router: RouterLLMProvider, messages: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false): Future[Message] {.async, gcsafe.} =
  let (role, provider) = router.getTargetProvider(messages, toolsSchema)
  
  try:
    return await provider.generate(messages, toolsSchema, forceJson)
  except CatchableError as e:
    if router.fallbackEnabled and role != rFallback and router.providers.hasKey(rFallback):
      echo "⚠️ [ROUTER] Échec du provider pour le rôle '", $role, "'. Bascule vers le Fallback..."
      return await router.providers[rFallback].generate(messages, toolsSchema, forceJson)
    else:
      raise e

method generateStream*(router: RouterLLMProvider, messages: seq[Message], onChunk: StreamCallback, toolsSchema: JsonNode = nil): Future[Message] {.async.} =
  let (role, provider) = router.getTargetProvider(messages, toolsSchema)
  try:
    return await provider.generateStream(messages, onChunk, toolsSchema)
  except CatchableError as e:
    if router.fallbackEnabled and role != rFallback and router.providers.hasKey(rFallback):
      echo "⚠️ [ROUTER] Échec du provider (Stream) pour le rôle '", $role, "'. Bascule vers le Fallback..."
      return await router.providers[rFallback].generateStream(messages, onChunk, toolsSchema)
    else:
      raise e

method getEmbedding*(router: RouterLLMProvider, text: string): Future[seq[float]] {.async, gcsafe.} =
  let provider = router.providers.getOrDefault(rMain, nil)
  if provider == nil: raise newException(CatchableError, "No Main Provider for Embeddings")
  try:
    return await provider.getEmbedding(text)
  except CatchableError as e:
    if router.fallbackEnabled and router.providers.hasKey(rFallback):
      return await router.providers[rFallback].getEmbedding(text)
    raise e

method countTokens*(router: RouterLLMProvider, text: string): int =
  let provider = router.providers.getOrDefault(rMain, nil)
  if provider != nil: return provider.countTokens(text)
  return text.len div 4

method getMaxContextTokens*(router: RouterLLMProvider): Future[int] {.async, gcsafe.} =
  let provider = router.providers.getOrDefault(rMain, nil)
  if provider != nil: return await provider.getMaxContextTokens()
  return 8192

method isAlive*(router: RouterLLMProvider): Future[bool] {.async, gcsafe.} =
  let provider = router.providers.getOrDefault(rMain, nil)
  if provider != nil: return await provider.isAlive()
  return false

method supportsTools*(router: RouterLLMProvider): bool =
  let provider = router.providers.getOrDefault(rTool, router.providers.getOrDefault(rMain, nil))
  if provider != nil: return provider.supportsTools()
  return false

method supportsVision*(router: RouterLLMProvider): bool =
  let provider = router.providers.getOrDefault(rMain, nil)
  if provider != nil: return provider.supportsVision()
  return false
