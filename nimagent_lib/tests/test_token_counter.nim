## test_token_counter.nim
## Unit tests for TokenCounter pluggable token counting.

import std/[asyncdispatch, unittest, sequtils]
import ../src/agent
import ../src/utils/token_counter
import ../src/providers/base
import ../src/messages

# =============================================================================
# MockProvider returning fixed count
# =============================================================================

type FixedCountProvider = ref object of LLMProvider
  fixedTokens: int

method countTokens*(p: FixedCountProvider, text: string): int =
  return p.fixedTokens

method getMaxContextTokens*(p: FixedCountProvider): Future[int] {.async.} =
  return 8192

proc newFixedCountProvider(tokens: int): FixedCountProvider =
  FixedCountProvider(fixedTokens: tokens)

# =============================================================================
# Test suite
# =============================================================================

suite "TokenCounter":
  test "heuristic counter: text.len div 4":
    let tc = newHeuristicTokenCounter()
    let p = newFixedCountProvider(42)
    let r = tc.count(p, "abcd")
    check r.tokens == 1
    check r.cntMethod == cmHeuristic
    check r.confidence == 0.5

  test "heuristic counter on longer text":
    let tc = newHeuristicTokenCounter()
    let p = newFixedCountProvider(42)
    let r = tc.count(p, "abcdefgh")
    check r.tokens == 2

  test "provider counter delegates to provider.countTokens":
    let tc = newProviderTokenCounter()
    let p = newFixedCountProvider(42)
    let r = tc.count(p, "any text")
    check r.tokens == 42
    check r.cntMethod == cmProvider
    check r.confidence == 0.9

  test "batch counting sums correctly":
    let tc = newHeuristicTokenCounter()
    let p = newFixedCountProvider(0)
    let batch = @["abcd", "abcdefgh", "abcdefghabcd"]
    let results = tc.countBatch(p, batch)
    check results.len == 3
    check results[0].tokens == 1
    check results[1].tokens == 2
    check results[2].tokens == 3
    check totalTokens(results) == 6

  test "agent default fallback when tokenCounter is nil":
    let p = newFixedCountProvider(7)
    let agent = newAgent("Test", p, config = defaultConfig())
    check agent.tokenCounter == nil
    check agent.countTokens("any") == 7

  test "agent uses custom tokenCounter when set":
    let p = newFixedCountProvider(7)
    let agent = newAgent("Test", p, config = defaultConfig())
    agent.tokenCounter = newHeuristicTokenCounter()
    check agent.countTokens("abcd") == 1

  suite "shareCounter swarm pattern":
    test "share counter between two agents":
      let p1 = newFixedCountProvider(10)
      let p2 = newFixedCountProvider(20)
      var lead = newAgent("Lead", p1, config = defaultConfig())
      lead.tokenCounter = newHeuristicTokenCounter()
      var sub = newAgent("Sub", p2, config = defaultConfig())
      check sub.tokenCounter == nil
      shareCounter(lead, sub)
      check sub.tokenCounter == lead.tokenCounter
      check sub.countTokens("abcd") == 1
