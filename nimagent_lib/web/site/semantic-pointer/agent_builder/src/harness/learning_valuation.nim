
import std/[tables, json]

type
  StrategyRating* = object
    successCount*: int
    failureCount*: int
    averageConfidence*: float

  LearningValuation* = ref object
    ## Évalue l'efficacité des stratégies employées par l'agent.
    strategyMap*: Table[string, StrategyRating]

proc newLearningValuation*(): LearningValuation =
  LearningValuation(strategyMap: initTable[string, StrategyRating]())

proc recordOutcome*(val: LearningValuation, strategy: string, success: bool) =
  if not val.strategyMap.hasKey(strategy):
    val.strategyMap[strategy] = StrategyRating(successCount: 0, failureCount: 0)
    
  if success:
    val.strategyMap[strategy].successCount += 1
  else:
    val.strategyMap[strategy].failureCount += 1

proc getStrategyWeight*(val: LearningValuation, strategy: string): float =
  ## Calcule un poids de confiance (0.0 à 1.0) pour une stratégie donnée.
  if not val.strategyMap.hasKey(strategy): return 0.5
  
  let s = val.strategyMap[strategy]
  let total = s.successCount + s.failureCount
  if total == 0: return 0.5
  
  return s.successCount.float / total.float
