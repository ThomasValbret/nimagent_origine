## ProposalNudger
## ==============
## Détecte la stagnation agentique et injecte un message de guidage ciblé
## pour aider les petits modèles à appeler `ctx_submit_patch_proposal`
## au lieu de rédiger un plan en langage naturel.
##
## Invariants :
## - Ne modifie jamais le workspace.
## - N'appelle jamais ctx_submit_patch_proposal à la place du LLM.
## - Se contente d'injecter un message System dans la mémoire de l'agent.
## - Ne peut être activé qu'après N cycles sans outil pertinent.

import std/[strutils, asyncdispatch, json, options, strformat]
import ../../agent
import ../core/context_types
import ./contextual_runtime_hooks

type
  NudgeStrategy* = enum
    nsMinimal    ## Rappel court : "utilise l'outil X"
    nsFull       ## Exemple JSON complet avec champs requis
    nsBlocking   ## Bloque la prochaine inférence jusqu'à ce que l'outil soit appelé

  NudgeDecision* = enum
    ndNoAction         ## Pas de nudge nécessaire
    ndNudgeSent        ## Nudge injecté
    ndAlreadyNudged    ## Nudge déjà envoyé, pas de doublon
    ndToolCalled       ## L'outil a été appelé : nudge terminé

  ProposalNudgerConfig* = object
    ## Nombre de cycles consécutifs sans appel à ctx_submit_patch_proposal
    ## avant de déclencher le nudge.
    stallThreshold*: int
    strategy*: NudgeStrategy
    ## Outil cible attendu
    targetTool*: string
    ## Nombre max de nudges consécutifs avant abandon
    maxNudges*: int
    ## Ajouter un exemple JSON dans le message (strategy >= nsFull)
    showJsonExample*: bool

  ProposalNudgerState* = object
    cyclesWithoutTargetTool*: int
    nudgesSent*: int
    lastNudgeAtCycle*: int
    toolCalled*: bool
    active*: bool

proc defaultNudgerConfig*(targetTool = "ctx_submit_patch_proposal"): ProposalNudgerConfig =
  ProposalNudgerConfig(
    stallThreshold: 3,
    strategy: nsFull,
    targetTool: targetTool,
    maxNudges: 2,
    showJsonExample: true
  )

proc buildNudgeMessage*(config: ProposalNudgerConfig, stallCycles: int, rootHint: string = "math.nim"): string =
  ## Génère le message de guidage injecté dans le contexte de l'agent.
  var msg = fmt"""
## ⚠️ Guidage Agentique — Action Formelle Requise

Tu as identifié le problème depuis {stallCycles} étapes sans soumettre de proposition formelle.

**Ne rédige pas un plan en français. Ne demande pas la permission. Ne génère pas de diff Markdown.**

L'action attendue est un appel d'outil JSON structuré à `{config.targetTool}`.

Tu n'as jamais le droit d'écrire directement sur disque.
La validation humaine intervient uniquement au stade de la *promotion*, qui est désactivée dans ce contexte.
"""

  if config.showJsonExample:
    msg &= fmt"""
### Format attendu

Appelle l'outil avec :

```json
{{
  "targetPath": "{rootHint}",
  "oldStart": <ligne_début>,
  "oldEnd": <ligne_fin>,
  "oldContent": "<contenu_exact_du_fichier_sans_modification>",
  "newContent": "<contenu_corrigé>",
  "rationale": "Description du correctif",
  "expectedTests": ["tests/test_math.nim"]
}}
```

**`oldContent` doit être une copie exacte** du texte lu via `ctx_read_raw_range`.
Ne jamais l'inventer ou le paraphraser.

Soumets maintenant avec `{config.targetTool}`.
"""
  return msg.strip()

proc initProposalNudger*(): ProposalNudgerState =
  ProposalNudgerState(
    cyclesWithoutTargetTool: 0,
    nudgesSent: 0,
    lastNudgeAtCycle: -1,
    toolCalled: false,
    active: true
  )

proc installProposalNudger*(
  agent: Agent,
  state: ContextualRuntimeState,
  config: ProposalNudgerConfig,
  nudgerState: ref ProposalNudgerState,
  rootHint: string = "math.nim"
): void =
  ## Installe le ProposalNudger sur les hooks de l'agent.
  ## - `onCycleEnd` : compte les cycles sans appel à l'outil cible.
  ##   Si le seuil est atteint, injecte le nudge dans la mémoire de l'agent.
  ## - `afterToolCall` : détecte quand l'outil cible est finalement appelé.
  ##   Désactive le nudger.

  if agent.hooks.isNil:
    agent.hooks = RuntimeHooks()

  # Hook after tool call : détecter l'appel à l'outil cible
  let oldAfterToolCall = agent.hooks.afterToolCall
  agent.hooks.afterToolCall = proc(a: Agent, toolName: string, toolRes: ToolResult): Future[void] {.async.} =
    if nudgerState[].active and toolName == config.targetTool:
      nudgerState[].toolCalled = true
      nudgerState[].active = false
      nudgerState[].cyclesWithoutTargetTool = 0
      let msg = "[ProposalNudger] Outil '" & config.targetTool & "' appelé. Nudger désactivé."
      state.trace.add(msg)

    if not oldAfterToolCall.isNil:
      await oldAfterToolCall(a, toolName, toolRes)

  # Hook on cycle end : compter les cycles, décider du nudge
  let oldOnCycleEnd = agent.hooks.onCycleEnd
  agent.hooks.onCycleEnd = proc(a: Agent, step: int, response: string): Future[void] {.async.} =
    if nudgerState[].active:
      # Vérifier si l'outil cible a été mentionné dans la réponse
      let toolMentioned = config.targetTool in response or
                          "ctx_submit" in response.toLowerAscii()

      if not toolMentioned or nudgerState[].toolCalled:
        nudgerState[].cyclesWithoutTargetTool += 1
      else:
        # L'outil est mentionné mais pas forcément appelé — on reset le compteur
        nudgerState[].cyclesWithoutTargetTool = 0

      let shouldNudge =
        nudgerState[].cyclesWithoutTargetTool >= config.stallThreshold and
        nudgerState[].nudgesSent < config.maxNudges and
        not nudgerState[].toolCalled

      if shouldNudge:
        let nudgeMsg = buildNudgeMessage(config, nudgerState[].cyclesWithoutTargetTool, rootHint)
        nudgerState[].nudgesSent += 1
        nudgerState[].lastNudgeAtCycle = step
        nudgerState[].cyclesWithoutTargetTool = 0  # reset après nudge

        # Injection dans la mémoire de travail de l'agent
        a.memory.addMessage(Message(role: User, content: nudgeMsg))

        let traceMsg = "[ProposalNudger] Nudge #" & $nudgerState[].nudgesSent &
                       " injecté au cycle " & $step
        state.trace.add(traceMsg)
        echo traceMsg

    if not oldOnCycleEnd.isNil:
      await oldOnCycleEnd(a, step, response)

proc nudgeDecision*(nudgerState: ProposalNudgerState): NudgeDecision =
  ## Retourne l'état actuel du nudger pour l'audit.
  if nudgerState.toolCalled:
    return ndToolCalled
  if not nudgerState.active:
    return ndAlreadyNudged
  if nudgerState.nudgesSent > 0:
    return ndNudgeSent
  return ndNoAction
