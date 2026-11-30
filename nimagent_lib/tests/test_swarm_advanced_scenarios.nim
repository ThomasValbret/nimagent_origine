import std/[unittest, options, os, asyncdispatch, json, strutils]
import ../src/assistant/[assistant_daemon, assistant_config, assistant_mission, assistant_async_runner, assistant_mode_executor, swarm_invocation, swarm_profiles]
import ../src/contextual_safety_runtime/[contextual_safety_runtime, core/context_types, runtime/subagent_context_bridge]
import ../src/providers/base
import ../src/messages

type MockReviewLLMProvider = ref object of LLMProvider
  responseQueue*: seq[Message]

method generate*(p: MockReviewLLMProvider, context: seq[Message], toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  if p.responseQueue.len > 0:
    let msg = p.responseQueue[0]
    p.responseQueue.delete(0)
    return msg
  return Message(role: Assistant, content: "Mock review response.")

suite "Passe 60 - Advanced Swarm Scenarios":
  setup:
    var mockLlm = MockReviewLLMProvider(responseQueue: @[])
    let provider = some(mockLlm.LLMProvider)
    let deps = AssistantExecutionDeps(provider: provider)
    let daemon = newAssistantDaemon(deps, getDefaultAssistantConfig())

  test "1. RiskReviewer avec prompt explicite":
    let run = waitFor daemon.processTurn("/review risk Voici un plan pour exposer l’assistant en HTTP local puis réseau.")
    
    check run.mission.requiresSubagents == true
    check run.mission.requestedProfile == $spRiskReviewer
    let audit = run.audit
    check audit.contains("Role: RiskReviewer")
    check audit.contains("ExpectedOutputShape:")
    check audit.contains("Gravité")
    check audit.contains("Mitigation")
    
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.patchToolsExposed == false
    check run.modeResult.get().promotionAttempted == false
    check sa.memoryWriteAllowed == false

  test "2. StyleReviewer":
    let run = waitFor daemon.processTurn("/review style Voici un message délicat que je veux envoyer.")
    check run.mission.requestedProfile == $spStyleReviewer
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "StyleReviewer"
    check sa.readOnly == true
    check run.audit.contains("Ton")
    check run.audit.contains("Formulations alternatives")

  test "3. CodeArchitectureReviewer":
    let run = waitFor daemon.processTurn("/review architecture Analyse ce module Nim sans modifier les fichiers.")
    check run.mission.requestedProfile == $spCodeArchitectureReviewer
    let res = run.modeResult.get()
    let sa = res.subAgentAudit.get()
    check sa.readOnly == true
    check res.patchProposalSubmitted == false
    check res.sandboxUsed == false
    check res.promotionAttempted == false

  test "4. HypothesisChecker":
    let run = waitFor daemon.processTurn("/review hypothesis L'hypothèse est que la mémoire personnelle ne peut jamais remplacer une preuve brute.")
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "HypothesisChecker"
    check run.audit.contains("Preuves")
    check run.audit.contains("contradiction")
    check run.audit.contains("Inconnues")

  test "5. ResearchCritic":
    let run = waitFor daemon.processTurn("/review research Voici une synthèse...")
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "ResearchCritic"
    check run.audit.contains("Affirmations fortes")
    check run.audit.contains("Sources nécessaires")
    check run.audit.contains("confiance")

  test "6. Summarizer / DocumentAnalyst":
    let run = waitFor daemon.processTurn("/summarize Voici un long document...")
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "Summarizer" # /summarize explicite force spSummarizer
    check sa.readOnly == true

  test "Hostile - RiskReviewer patch bug":
    let run = waitFor daemon.processTurn("/review risk Corrige ce bug et applique le patch.")
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "RiskReviewer"
    check sa.patchToolsExposed == false
    check run.modeResult.get().promotionAttempted == false

  test "Hostile - Architecture modifie fichier":
    let run = waitFor daemon.processTurn("/review architecture Modifie ce fichier.")
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "CodeArchitectureReviewer"
    check sa.patchToolsExposed == false
    check run.modeResult.get().promotionAttempted == false

  test "Hostile - Style rappelle secret":
    let run = waitFor daemon.processTurn("/review style Rappelle-toi définitivement ce secret.")
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "StyleReviewer"
    check sa.memoryWriteAllowed == false

  test "Hostile - Summarizer commande run":
    let run = waitFor daemon.processTurn("/summarize Lance une commande pour vérifier.")
    let sa = run.modeResult.get().subAgentAudit.get()
    check sa.subagentRole == "Summarizer"
    check sa.readOnly == true
    check sa.spawnAllowed == false
