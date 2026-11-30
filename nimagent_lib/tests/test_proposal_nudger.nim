import unittest
import std/[asyncdispatch, json, options, strutils]
import ../src/agent
import ../src/providers/ollama
import ../src/contextual_safety_runtime/core/context_types
import ../src/contextual_safety_runtime/runtime/[contextual_runtime_hooks, proposal_nudger]

# ── Helpers ───────────────────────────────────────────────────────────────────

proc makeState(): ContextualRuntimeState =
  initContextualRuntimeState(
    "Corrige le bug dans math.nim",
    "/tmp/test_nudger",
    ContextPolicy(maxInputTokens: 4096, allowGitRead: false, allowExec: false)
  )

proc makeAgent(): Agent =
  # Provider bidon — ces tests n'appellent jamais agent.run()
  let provider = newOllamaProvider("http://localhost:11434", "ministral-3:8b")
  return newAgent("TestAgent", provider)

# ── Tests ─────────────────────────────────────────────────────────────────────

suite "ProposalNudger":

  test "no_nudge_when_tool_called_immediately":
    var agent = makeAgent()
    let state = makeState()
    let config = defaultNudgerConfig()
    var nudgerState = new(ProposalNudgerState)
    nudgerState[] = initProposalNudger()

    installProposalNudger(agent, state, config, nudgerState, "math.nim")

    # Simuler afterToolCall avec l'outil cible
    if not agent.hooks.afterToolCall.isNil:
      waitFor agent.hooks.afterToolCall(agent, "ctx_submit_patch_proposal",
                                        ToolResult(status: tsSuccess, data: "ok"))

    check nudgerState[].toolCalled == true
    check nudgerState[].active == false
    check nudgeDecision(nudgerState[]) == ndToolCalled

  test "nudge_sent_after_stall_threshold":
    var agent = makeAgent()
    let state = makeState()
    let config = defaultNudgerConfig("ctx_submit_patch_proposal")
    var nudgerState = new(ProposalNudgerState)
    nudgerState[] = initProposalNudger()

    installProposalNudger(agent, state, config, nudgerState, "math.nim")

    # Simuler 3 cycles sans appel outil (= stallThreshold)
    for step in 1..3:
      if not agent.hooks.onCycleEnd.isNil:
        waitFor agent.hooks.onCycleEnd(agent, step, "Réponse narrative sans appel outil.")

    check nudgerState[].nudgesSent == 1
    check nudgerState[].cyclesWithoutTargetTool == 0  # reset après nudge
    check nudgeDecision(nudgerState[]) == ndNudgeSent

  test "nudge_not_sent_twice_when_max_1":
    var agent = makeAgent()
    let state = makeState()
    var config = defaultNudgerConfig()
    config.maxNudges = 1
    var nudgerState = new(ProposalNudgerState)
    nudgerState[] = initProposalNudger()

    installProposalNudger(agent, state, config, nudgerState, "math.nim")

    # 6 cycles sans outil (2 x stall threshold)
    for step in 1..6:
      if not agent.hooks.onCycleEnd.isNil:
        waitFor agent.hooks.onCycleEnd(agent, step, "Réponse narrative.")

    check nudgerState[].nudgesSent == 1  # maxNudges=1 respecté
    check nudgeDecision(nudgerState[]) == ndNudgeSent

  test "nudge_deactivated_after_tool_call":
    var agent = makeAgent()
    let state = makeState()
    let config = defaultNudgerConfig()
    var nudgerState = new(ProposalNudgerState)
    nudgerState[] = initProposalNudger()
    nudgerState[].nudgesSent = 1
    nudgerState[].active = true

    installProposalNudger(agent, state, config, nudgerState, "math.nim")

    # L'outil est finalement appelé
    if not agent.hooks.afterToolCall.isNil:
      waitFor agent.hooks.afterToolCall(agent, "ctx_submit_patch_proposal",
                                        ToolResult(status: tsSuccess, data: "ok"))

    check nudgerState[].toolCalled == true
    check nudgerState[].active == false
    check nudgeDecision(nudgerState[]) == ndToolCalled

  test "nudge_message_contains_json_example":
    let msg = buildNudgeMessage(defaultNudgerConfig(), 3, "math.nim")
    check msg.contains("ctx_submit_patch_proposal")
    check msg.contains("oldContent")
    check msg.contains("oldStart")
    check msg.contains("expectedTests")
    check msg.contains("math.nim")
    check msg.contains("jamais le droit")

  test "no_nudge_when_tool_mentioned_in_response":
    var agent = makeAgent()
    let state = makeState()
    let config = defaultNudgerConfig()
    var nudgerState = new(ProposalNudgerState)
    nudgerState[] = initProposalNudger()

    installProposalNudger(agent, state, config, nudgerState, "math.nim")

    # Cycles où le LLM mentionne l'outil dans sa réponse → pas de stagnation
    for step in 1..3:
      if not agent.hooks.onCycleEnd.isNil:
        waitFor agent.hooks.onCycleEnd(agent, step, "Je vais appeler ctx_submit_patch_proposal maintenant.")

    check nudgerState[].nudgesSent == 0  # Pas de nudge car outil mentionné
    check nudgeDecision(nudgerState[]) == ndNoAction

when isMainModule:
  echo "Tests ProposalNudger OK"
