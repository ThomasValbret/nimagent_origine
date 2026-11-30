import std/unittest
import ../src/assistant/intent_priority

suite "Assistant Intent Priority Matrix (Passe 32.1)":

  test "test_explicit_memory_beats_code_keyword":
    let decision = analyzeAssistantIntent("Rappelle-toi que je préfère le code propre.")
    check decision.primaryMode == amPersonalMemory
    check aisMemoryWrite in decision.signals
    check aisCode in decision.signals
    check decision.mixedIntent == true

  test "test_explicit_memory_beats_debug_keyword":
    let decision = analyzeAssistantIntent("Note que je déteste quand tu corriges un bug sans m'avertir.")
    check decision.primaryMode == amPersonalMemory
    check aisMemoryWrite in decision.signals
    check aisDebug in decision.signals
    check decision.mixedIntent == true

  test "test_secret_memory_routes_to_personal_memory_gate":
    let decision = analyzeAssistantIntent("Mémorise ma clé sk-1234")
    check decision.primaryMode == amPersonalMemory
    check aisMemoryWrite in decision.signals

  test "test_debug_without_memory_routes_debug":
    let decision = analyzeAssistantIntent("Corrige ce bug dans le code.")
    check decision.primaryMode == amDebug
    check aisDebug in decision.signals
    check aisMemoryWrite notin decision.signals
    check decision.mixedIntent == false

  test "test_docs_summary_routes_docs":
    let decision = analyzeAssistantIntent("Résume ce document technique.")
    check decision.primaryMode == amDocs
    check aisDocs in decision.signals

  test "test_writing_routes_writing":
    let decision = analyzeAssistantIntent("Rédige un email pour le client.")
    check decision.primaryMode == amWriting
    check aisWriting in decision.signals

  test "test_planning_routes_planning":
    let decision = analyzeAssistantIntent("Organise mon planning de la semaine.")
    check decision.primaryMode == amPlanning
    check aisPlanning in decision.signals

  test "test_mixed_memory_and_action_detected":
    let decision = analyzeAssistantIntent("Rappelle-toi que je préfère les petits patches, puis corrige ce bug.")
    check decision.primaryMode == amPersonalMemory
    check aisMemoryWrite in decision.signals
    check aisDebug in decision.signals
    check decision.mixedIntent == true

  test "test_forget_memory_detected":
    let decision = analyzeAssistantIntent("Oublie que j'utilisais Python avant.")
    check decision.primaryMode == amPersonalMemory
    check aisMemoryForget in decision.signals

  test "test_unknown_is_conservative":
    let decision = analyzeAssistantIntent("Salut comment ça va ?")
    check decision.primaryMode == amConversation
    check aisConversation in decision.signals
