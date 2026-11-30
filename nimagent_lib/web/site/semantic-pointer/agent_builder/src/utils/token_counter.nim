## Token Counter — Optional accurate token counting for nimagent
##
## The default fallback (provider.countTokens → text.len div 4) is preserved.
## This module provides pluggable counters for higher accuracy.
##
## Usage:
##   agent.tokenCounter = newProviderTokenCounter()  # delegate to provider
##   agent.tokenCounter = newHeuristicTokenCounter() # explicit fallback
##   agent.tokenCounter = myCustomCounter             # user-defined
##
## In a swarm, a shared counter ensures consistent accounting:
##   for sub in swarm: sub.tokenCounter = leadAgent.tokenCounter

import ../providers/base
import ../utils/json_compat
import std/[tables, sequtils]

type
  CountMethod* = enum
    cmHeuristic   ## len div 4 (default fallback, always available)
    cmProvider    ## Delegated to provider.countTokens
    cmCustom      ## User-provided implementation

  CountResult* = object
    tokens*: int
    cntMethod*: CountMethod
    confidence*: float  ## 0.0–1.0 heuristic=0.5, provider=0.9, custom varies

  TokenCounter* = ref object of RootObj
    ## Pluggable token counter. Override `count` for custom logic.

method count*(tc: TokenCounter, provider: LLMProvider, text: string): CountResult {.base.} =
  ## Base method — delegates to provider by default.
  let toks = provider.countTokens(text)
  CountResult(tokens: toks, cntMethod: cmProvider, confidence: 0.9)

# ---------------------------------------------------------------------------
# Heuristic counter (explicit fallback)
# ---------------------------------------------------------------------------

type HeuristicTokenCounter = ref object of TokenCounter

method count*(tc: HeuristicTokenCounter, provider: LLMProvider, text: string): CountResult =
  ## Fast heuristic: len div 4. Zero dependencies.
  CountResult(tokens: text.len div 4, cntMethod: cmHeuristic, confidence: 0.5)

proc newHeuristicTokenCounter*(): TokenCounter =
  ## Creates a heuristic counter (len div 4).
  HeuristicTokenCounter()

# ---------------------------------------------------------------------------
# Provider-delegated counter
# ---------------------------------------------------------------------------

type ProviderTokenCounter = ref object of TokenCounter

method count*(tc: ProviderTokenCounter, provider: LLMProvider, text: string): CountResult =
  ## Delegates to provider.countTokens. Best when provider has a real tokenizer.
  CountResult(tokens: provider.countTokens(text), cntMethod: cmProvider, confidence: 0.9)

proc newProviderTokenCounter*(): TokenCounter =
  ## Creates a counter that delegates to provider.countTokens.
  ProviderTokenCounter()

# ---------------------------------------------------------------------------
# Multi-text counter (batch counting for swarm accounting)
# ---------------------------------------------------------------------------

proc countBatch*(tc: TokenCounter, provider: LLMProvider, texts: seq[string]): seq[CountResult] =
  ## Counts a batch of texts. Useful for swarm token accounting.
  for text in texts:
    result.add(tc.count(provider, text))

proc totalTokens*(results: seq[CountResult]): int =
  ## Sums tokens from a batch of results.
  for r in results:
    result += r.tokens


