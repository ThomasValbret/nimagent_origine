## test_cognitive.nim
## Unit tests for cognitive templates and appliance decomposition strategies.

import std/[unittest, strutils, json, asyncdispatch]
import ../src/autonomous_harness/templates
import ../src/reflexive/appliance
import ../src/autonomous_harness/long_term_task
import ../src/autonomous_harness/mission_planner
import ../src/agent
import ../src/providers/base
import ../src/memory/basic_memory
import ../src/utils/json_compat

# =============================================================================
# Mock provider for appliance tests
# =============================================================================

type MockProvider = ref object of LLMProvider

method generate*(p: MockProvider, messages: seq[Message],
    toolsSchema: JsonNode = nil, forceJson: bool = false, responseSchema: JsonNode = nil): Future[Message] {.async.} =
  return Message(role: Assistant, content: "mock response")

method countTokens*(p: MockProvider, text: string): int = text.len div 4

proc newMockProvider(): MockProvider = MockProvider()

# =============================================================================
# Template tests
# =============================================================================

suite "Cognitive Templates":
  test "defaultTemplates returns 4 templates":
    let templates = defaultTemplates()
    check templates.len == 4
    check templates[0].name == "build_api"
    check templates[1].name == "write_docs"
    check templates[2].name == "code_review"
    check templates[3].name == "debug_issue"

  test "matchTemplate exact match":
    let templates = defaultTemplates()
    let t = matchTemplate("build api for users", templates)
    check not t.isEmpty()
    check t.name == "build_api"

  test "matchTemplate partial match":
    let templates = defaultTemplates()
    let t = matchTemplate("we need to debug the crash", templates)
    check not t.isEmpty()
    check t.name == "debug_issue"

  test "matchTemplate no match returns empty":
    let templates = defaultTemplates()
    let t = matchTemplate("make coffee and relax", templates)
    check t.isEmpty()

  test "template steps have correct dependencies":
    let templates = defaultTemplates()
    let t = templates[0]  # build_api
    check t.steps.len == 6
    check t.steps[0].dependsOn.len == 0
    check t.steps[1].dependsOn == @[0]
    check t.steps[2].dependsOn == @[1]
    check t.steps[5].dependsOn == @[4]

# =============================================================================
# Appliance decomposition tests
# =============================================================================

suite "Mission Planner Decomposition":
  test "decompose auto selects heuristic for short objective by default":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    check planner.decomposeStrategy == dsAuto

    # "build a login system" is 4 words (<= maxWordsForHeuristic=5), triggers dsHeuristic
    let steps = waitFor planner.generatePlan(agent, "build a login system", "")
    check steps.len == 4
    check steps[0].description == "Research requirements and existing code"

  test "decompose auto selects template for exact match":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    let steps = waitFor planner.generatePlan(agent, "build api for user management", "")
    check steps.len == 6
    check steps[0].description == "Research requirements and existing code"
    check steps[1].description == "Design architecture and endpoints"
    check steps[1].dependsOn.len == 1
    check steps[1].dependsOn[0] == steps[0].id

  test "decompose heuristic review path":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposeStrategy = dsHeuristic
    let steps = waitFor planner.generatePlan(agent, "audit the security layer", "")
    check steps.len == 4
    check steps[0].description == "Gather code under review"

  test "decompose heuristic default path":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposeStrategy = dsHeuristic
    let steps = waitFor planner.generatePlan(agent, "something vague", "")
    check steps.len == 3
    check steps[0].description.contains("Clarify objective")

  test "decompose template build_api explicit":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposeStrategy = dsTemplate

    let steps = waitFor planner.generatePlan(agent, "build api for user management", "")
    check steps.len == 6
    check steps[0].description == "Research requirements and existing code"
    check steps[1].description == "Design architecture and endpoints"
    check steps[1].dependsOn.len == 1
    check steps[1].dependsOn[0] == steps[0].id

  test "decompose template fallback when no match":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposeStrategy = dsTemplate

    let steps = waitFor planner.generatePlan(agent, "make coffee and relax", "")
    check steps.len == 0 # Falls back to LLM, which returns empty on mock provider

  test "decompose auto selects heuristic for long objective without template":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposePolicy.allowLLM = false # force heuristic
    ## 20-word objective with no template match should fall back to heuristic
    let longObj = "we need to analyze the current system and understand why it is failing so badly every day now"
    let steps = waitFor planner.generatePlan(agent, longObj, "")
    check steps.len == 3
    check steps[0].description.contains("Clarify objective")

  test "decompose auto selects LLM for long objective when allowed":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposePolicy.allowLLM = true
    planner.decomposePolicy.maxWordsForHeuristic = 5
    let longObj = "we need to analyze the current system and understand why it is failing so badly every day now"
    # Selects LLM, which returns empty on mock provider invalid JSON
    let steps = waitFor planner.generatePlan(agent, longObj, "")
    check steps.len == 0

  test "decompose auto selects heuristic for partial match below threshold":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposePolicy.minScoreForTemplate = 20  ## Impossibly high
    planner.decomposePolicy.allowLLM = false
    ## Use an objective that triggers NO heuristic keyword (no "build"/"review")
    ## so dsHeuristic falls through to the 3-step default path.
    let steps = waitFor planner.generatePlan(agent, "analyze the data quietly", "")
    check steps.len == 3
    check steps[0].description.contains("Clarify objective")

  test "newMissionPlanner defaults":
    let planner = newMissionPlanner()
    check planner.decomposeStrategy == dsAuto
    check planner.decomposePolicy.maxWordsForHeuristic == 5
    check planner.decomposePolicy.minScoreForTemplate == 8
    check planner.decomposePolicy.allowLLM == true

  test "decompose template debug_issue":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposeStrategy = dsTemplate

    let steps = waitFor planner.generatePlan(agent, "fix the memory leak", "")
    check steps.len == 5
    check steps[0].description == "Reproduce and isolate the issue"
    check steps[4].description == "Document root cause"

  test "decompose LLM fallback returns empty on invalid JSON":
    let provider = newMockProvider()
    let agent = newAgent("Test", provider, config = defaultConfig())
    let planner = newMissionPlanner()
    planner.decomposeStrategy = dsLLM

    let steps = waitFor planner.generatePlan(agent, "plan something complex", "")
    check steps.len == 0