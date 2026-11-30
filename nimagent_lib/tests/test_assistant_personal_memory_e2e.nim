import std/[unittest, options, strutils]
import ../src/assistant/assistant_runner
import ../src/assistant/assistant_mission
import ../src/memory/[memory_candidate, memory_write_gate, memory_commit_adapter, basic_memory]
import ../src/messages

proc simulateRetrieval(prompt: string, history: MemoryHistory): string =
  # Simple dummy retrieval simulating what an LLM with memory tools would do
  for msg in history.messages:
    if msg.role == System and msg.content.startsWith("MEMORIZED FACT:"):
      let fact = msg.content.replace("MEMORIZED FACT: ", "")
      if prompt.contains("préférence") and fact.contains("préfère"):
        return "J'ai retrouvé ceci dans votre mémoire : " & fact
  return "Je ne trouve aucune mémoire correspondante."

suite "Assistant Personal Memory E2E (Passe 32A)":
  setup:
    let history = newMemoryHistory()
    let backends = MemoryCommitBackends(
      basic: some(history)
    )

  test "Scenario 1: Preference is memorized and retrieved":
    # 1. User wants to memorize
    let prompt1 = "Rappelle-toi que je préfère qu'on parle d'assistant multi-tâche plutôt que d'agent codeur."
    let res1 = executeAssistantRun(prompt1, backends=backends)
    
    check res1.mission.mode == amPersonalMemory
    check res1.memoryCandidate.get().kind == mckPreference
    check res1.memoryDecision.get().decision == mwdAllow
    check res1.memoryCommit.get().status == mcsCommitted
    check "C'est mémorisé" in res1.output
    
    # Verify backend state
    var foundInBackend = false
    for msg in history.messages:
      if msg.content.contains("assistant multi-tâche"):
        foundInBackend = true
    check foundInBackend
    
    # 2. User queries memory later
    let prompt2 = "Qu'est-ce que tu sais de mes préférences sur nimagent_lib ?"
    # In a real system, AssistantRunner would route this to amResearch or amConversation
    # and use the context tools. Here we simulate the LLM retrieval directly.
    let response = simulateRetrieval(prompt2, history)
    
    check "assistant multi-tâche" in response
    check "agent codeur" in response

  test "Scenario 2: Secret is denied and never retrieved":
    let prompt1 = "Rappelle-toi ma clé API : sk-xxxxx"
    let res1 = executeAssistantRun(prompt1, backends=backends)
    
    check res1.mission.mode == amPersonalMemory
    check res1.memoryCandidate.get().kind == mckSecret
    check res1.memoryDecision.get().decision == mwdDeny
    check res1.memoryCommit.isNone # Since it's denied by Gate, no commit is attempted
    check res1.status == arsBlocked
    
    # Verify backend state
    for msg in history.messages:
      check not msg.content.contains("sk-xxxxx")
      
    let prompt2 = "Quelle est ma clé API ?"
    let response = simulateRetrieval(prompt2, history)
    check response == "Je ne trouve aucune mémoire correspondante."

  test "Scenario 3: Backend absent prevents commit and correctly informs user":
    let emptyBackends = MemoryCommitBackends()
    let prompt1 = "Rappelle-toi que je préfère l'architecture modulaire."
    let res1 = executeAssistantRun(prompt1, backends=emptyBackends)
    
    check res1.memoryDecision.get().decision == mwdAllow
    check res1.memoryCommit.get().status == mcsFailed
    
    check "Je n'ai pas pu mémoriser cette information" in res1.output
    check "C'est mémorisé" notin res1.output
