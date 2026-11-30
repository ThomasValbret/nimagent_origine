## Context Composer
## =================
## Sélection intelligente du contexte avant chaque inférence LLM.
## Choix des skills, épisodes, et état mission à injecter.
## Gestion de budget tokens pour éviter l'explosion de contexte.
##
## Indépendant du système de contrôle CLI/socket.

import std/[json, strutils, sequtils, math, algorithm]
import ../skills/skill_manager
import ../memory/episodic
import ../memory/semantic
import ../memory/working
import ../autonomous_harness/mission_manager
import ../autonomous_harness/long_term_task
import ../messages

# ─── Types ───

type
  TokenBudget* = object
    maxTokens*: int          ## Limite totale de tokens pour le contexte
    systemReserve*: int     ## Réservé pour le system prompt
    conversationReserve*: int  ## Réservé pour la conversation courante
    skillBudget*: int       ## Budget pour les skills
    episodeBudget*: int     ## Budget pour les épisodes
    missionBudget*: int     ## Budget pour l'état mission

  ContextComposer* = ref object
    tokenBudget*: TokenBudget
    skillManager*: SkillManager
    episodicMem*: EpisodicMemory
    semanticMem*: SemanticMemory
    workingMem*: WorkingMemory
    missionControl*: MissionControl
    lastComposition*: string  ## Pour éviter les changements brusques

# ─── Budget par défaut ───

proc defaultTokenBudget*(maxTokens: int = 8192): TokenBudget =
  ## Répartition par défaut du budget tokens.
  let sys = min(500, maxTokens div 10)
  let conv = min(4000, maxTokens div 2)
  let remaining = maxTokens - sys - conv
  TokenBudget(
    maxTokens: maxTokens,
    systemReserve: sys,
    conversationReserve: conv,
    skillBudget: remaining div 3,
    episodeBudget: remaining div 3,
    missionBudget: remaining div 3
  )

# ─── Construction ───

proc newContextComposer*(skillManager: SkillManager = nil;
                         episodicMem: EpisodicMemory = nil;
                         semanticMem: SemanticMemory = nil;
                         workingMem: WorkingMemory = nil;
                         missionControl: MissionControl = nil;
                         maxTokens: int = 8192): ContextComposer =
  ContextComposer(
    tokenBudget: defaultTokenBudget(maxTokens),
    skillManager: skillManager,
    episodicMem: episodicMem,
    semanticMem: semanticMem,
    workingMem: workingMem,
    missionControl: missionControl,
    lastComposition: ""
  )

# ─── Estimation tokens (naïve) ───

proc estimateTokens*(text: string): int =
  ## Estimation grossière: ~4 chars par token (anglais).
  ## À remplacer par un vrai tokenizer si disponible.
  result = text.len div 4
  if result == 0 and text.len > 0: result = 1

proc estimateMessageTokens*(msgs: seq[Message]): int =
  for m in msgs:
    result += estimateTokens(m.content)
    for tc in m.toolCalls:
      result += estimateTokens(tc.name & tc.arguments)

# ─── Skill selection ───

proc selectSkills*(composer: ContextComposer; objective: string;
                   maxTokens: int): seq[tuple[name, content: string]] =
  ## Sélectionne les skills pertinents par matching mots-clés.
  ## Version basique: chaque skill est scored par overlap lexical.
  if composer.skillManager == nil or composer.skillManager.skills.len == 0:
    return @[]

  let objWords = objective.toLowerAscii().split(Whitespace + {'.', ',', ';', '!', '?'})
  var scored: seq[tuple[score: float, name, content: string]] = @[]

  for skill in composer.skillManager.skills:
    var score = 0.0
    let skillWords = skill.content.toLowerAscii().split(Whitespace + {'.', ',', ';', '!', '?'})
    for ow in objWords:
      if ow.len < 3: continue
      for sw in skillWords:
        if sw.len < 3: continue
        if ow == sw: score += 1.0
        elif ow in sw or sw in ow: score += 0.5
    if score > 0:
      scored.add((score, skill.name, skill.content))

  ## Trier par score décroissant
  scored.sort(proc(a, b: auto): int = cmp(b.score, a.score))

  ## Prendre les meilleurs jusqu'à épuisement du budget
  var used = 0
  for s in scored:
    let tokens = estimateTokens(s.content)
    if used + tokens > maxTokens: break
    result.add((s.name, s.content))
    used += tokens

# ─── Episode selection ───

proc selectEpisodes*(composer: ContextComposer; objective: string;
                     maxTokens: int): seq[string] =
  ## Récupère les épisodes épisodiques pertinents.
  if composer.episodicMem == nil or composer.episodicMem.episodes.len == 0:
    return @[]

  let relevant = composer.episodicMem.retrieveSimilar(objective, limit = 20)
  var used = 0
  for ep in relevant:
    let text = "[" & $ep.when_field & "] " & ep.who & ": " & ep.what
    let tokens = estimateTokens(text)
    if used + tokens > maxTokens: break
    result.add(text)
    used += tokens

# ─── Mission state injection ───

proc getMissionContext*(composer: ContextComposer; maxTokens: int): string =
  ## Récupère le résumé de la mission active.
  if composer.missionControl == nil: return ""
  let ms = composer.missionControl.getActiveMission()
  if ms == nil: return ""

  var lines: seq[string] = @[]
  lines.add("MISSION ACTIVE: " & ms.task.objective)
  lines.add("Status: " & $ms.task.status)
  if ms.task.steps.len > 0:
    let nextIdx = ms.task.getNextExecutableStepIndex()
    lines.add("Progress: " & $ms.task.currentStepIndex & "/" & $ms.task.steps.len)
    if nextIdx >= 0:
      lines.add("Next step: " & ms.task.steps[nextIdx].description)
    elif ms.task.currentStepIndex < ms.task.steps.len:
      lines.add("Current step: " & ms.task.steps[ms.task.currentStepIndex].description)
    ## Add recent completed steps (last 3)
    var completed = 0
    for i in countdown(ms.task.steps.high, 0):
      if ms.task.steps[i].status == Completed:
        lines.add("Done: " & ms.task.steps[i].description & " → " & ms.task.steps[i].output)
        completed += 1
        if completed >= 3: break

  let full = lines.join("\n")
  if estimateTokens(full) <= maxTokens:
    return full
  else:
    ## Truncate from the end (keep mission name and status)
    return "MISSION ACTIVE: " & ms.task.objective & "\nStatus: " & $ms.task.status

# ─── Working Memory injection ───

proc getWorkingContext*(composer: ContextComposer; maxTokens: int): string =
  ## Récupère les items actifs de la mémoire de travail.
  if composer.workingMem == nil or composer.workingMem.slot_count == 0:
    return ""
  var lines: seq[string] = @[]
  lines.add("WORKING MEMORY:")
  for i in 0..<composer.workingMem.max_slots:
    let item = composer.workingMem.slots[i]
    if item.activation > 0.1:
      lines.add("  [" & $item.binding & "] " & item.content)
  let full = lines.join("\n")
  if estimateTokens(full) <= maxTokens:
    return full
  return ""

# ─── Composition complète ───

proc composeContext*(composer: ContextComposer; objective: string;
                     currentMessages: seq[Message]): seq[Message] =
  ## Construit le contexte complet avec sélection intelligente.
  ## Retourne les messages à injecter AVANT la conversation courante.

  let convTokens = estimateMessageTokens(currentMessages)
  let remaining = composer.tokenBudget.maxTokens - composer.tokenBudget.systemReserve - convTokens

  if remaining <= 0:
    ## Pas de place pour du contexte enrichi
    return currentMessages

  ## Répartition dynamique du budget restant
  var skillB = composer.tokenBudget.skillBudget
  var epB = composer.tokenBudget.episodeBudget
  var misB = composer.tokenBudget.missionBudget
  let totalBudget = skillB + epB + misB

  ## Si un budget est nul, redistribuer
  if totalBudget > remaining:
    let ratio = remaining.float / totalBudget.float
    skillB = int(skillB.float * ratio)
    epB = int(epB.float * ratio)
    misB = int(misB.float * ratio)

  var enriched: seq[Message] = @[]

  ## 1. Mission context (haute priorité)
  let missionCtx = composer.getMissionContext(misB)
  if missionCtx.len > 0:
    enriched.add(Message(role: System, content: "[MISSION CONTEXT]\n" & missionCtx))

  ## 2. Working memory
  let wmCtx = composer.getWorkingContext(min(200, remaining))
  if wmCtx.len > 0:
    enriched.add(Message(role: System, content: wmCtx))

  ## 3. Skills pertinents
  let selected = composer.selectSkills(objective, skillB)
  if selected.len > 0:
    var skillText = "[SKILLS ACTIVE]\n"
    for s in selected:
      skillText &= "### " & s.name & "\n" & s.content & "\n"
    enriched.add(Message(role: System, content: skillText))

  ## 4. Episodes pertinents
  let episodes = composer.selectEpisodes(objective, epB)
  if episodes.len > 0:
    var epText = "[RELEVANT EPISODES]\n"
    for e in episodes:
      epText &= "- " & e & "\n"
    enriched.add(Message(role: System, content: epText))

  ## 5. Append current messages
  enriched.add(currentMessages)

  ## Cohérence: if the enriched system prompt is too similar to last composition,
  ## skip it to avoid oscillation (simple stability heuristic)
  let newComp = enriched.mapIt(it.content).join("\n")
  if newComp == composer.lastComposition and enriched.len > currentMessages.len + 1:
    ## Too similar, just return current messages with mission context
    var minimal: seq[Message] = @[]
    if missionCtx.len > 0:
      minimal.add(Message(role: System, content: "[MISSION CONTEXT]\n" & missionCtx))
    minimal.add(currentMessages)
    return minimal

  composer.lastComposition = newComp
  return enriched

# ─── Stats ───

proc getComposerStats*(composer: ContextComposer): JsonNode =
  var totalSkills = 0
  var totalEpisodes = 0
  if composer.skillManager != nil: totalSkills = composer.skillManager.skills.len
  if composer.episodicMem != nil: totalEpisodes = composer.episodicMem.episodes.len
  %*{
    "tokenBudget": {
      "max": composer.tokenBudget.maxTokens,
      "system": composer.tokenBudget.systemReserve,
      "conversation": composer.tokenBudget.conversationReserve,
      "skills": composer.tokenBudget.skillBudget,
      "episodes": composer.tokenBudget.episodeBudget,
      "mission": composer.tokenBudget.missionBudget
    },
    "available": {
      "skills": totalSkills,
      "episodes": totalEpisodes,
      "workingSlots": if composer.workingMem != nil: composer.workingMem.slot_count else: 0
    }
  }
