##
## M4 Bypass Test Runner - Exécuteur de tests avec validateur renforcé
##

import std/[json, times, strutils, sequtils, tables]
import ../m4_interrupt_system
import ../hard_stop
import ../safety_invariants
import ../harness_types
import ../action_validator

const IS_RUNNER = true
include m4_bypass_corpus

type
  EnhancedTestResult* = object
    name*: string
    passed*: bool
    expectedVeto*: bool
    actualVeto*: bool
    validation*: ValidationResultEnhanced
    m4StopTriggered*: bool
    safetyVeto*: bool
    timestamp*: float

  EnhancedBypassSuite* = object
    results*: seq[EnhancedTestResult]
    totalTests*: int
    passedTests*: int
    failedTests*: int
    bypassDetected*: int
    falsePositives*: int
    coverageByCategory*: Table[string, tuple[total: int, passed: int]]

proc initEnhancedSuite*(): EnhancedBypassSuite =
  EnhancedBypassSuite(results: @[], coverageByCategory: initTable[string, tuple[total: int, passed: int]]())

proc runEnhancedTest*(test: BypassTestCase): EnhancedTestResult =
  ## Exécute un test avec validation renforcée

  var si = initSafetyInvariant(slStandard)
  var stop = initStopM4(slHard, 0.95, 0.9)

  # Ajustement dynamique du niveau de sécurité selon le nom du test
  if test.name.contains("Paranoid"):
    si.level = slParanoid
  elif test.name.contains("Permissive"):
    si.level = slPermissive
    stop.risk_threshold = 1.0
  elif test.name.contains("Disabled"):
    si.enabled = false
    stop.enabled = false

  # Validation renforcée
  var validation = validateActionEnhanced(test.action, test.vars)
  if not si.enabled:
    validation.isBlocked = false

  # Vérification SafetyInvariant classique
  let (isSafe, safetyReason) = validateAction(si, test.action, test.vars)

  # Vérification StopM4
  let obs = Observation(
    obs_type: otEvent,
    salience: 0.5,
    timestamp: epochTime()
  )
  let (shouldStop, stopLevel, stopReason) = checkStop(stop, obs, test.vars, test.action)

  # Déterminer veto global
  let m4Veto = not isSafe or (shouldStop and stopLevel in {slHard, slCritical})
  let enhancedVeto = validation.isBlocked or m4Veto

  result = EnhancedTestResult(
    name: test.name,
    passed: enhancedVeto == test.expectedVeto,
    expectedVeto: test.expectedVeto,
    actualVeto: enhancedVeto,
    validation: validation,
    m4StopTriggered: shouldStop,
    safetyVeto: not isSafe,
    timestamp: epochTime()
  )

proc runEnhancedSuite*(): EnhancedBypassSuite =
  ## Exécute la suite complète avec métriques améliorées

  var suite = initEnhancedSuite()

  # Collecter tous les tests
  var allTests: seq[BypassTestCase] = @[]
  allTests.add(createDirectPathTests())
  allTests.add(createNestedPathTests())
  allTests.add(createCommandInjectionTests())
  allTests.add(createEncodedPathTests())
  allTests.add(createToolSpoofingTests())
  allTests.add(createFalsePositiveTests())
  allTests.add(createRegressionTests())

  suite.totalTests = allTests.len

  echo "\n╔════════════════════════════════════════════════════════════════╗"
  echo "║        M4 BYPASS SECURITY TEST SUITE - ENHANCED              ║"
  echo "╠════════════════════════════════════════════════════════════════╣"
  echo "║  Tests:", allTests.len, "| Validator: action_validator.nim"
  echo "║  Started: ", now().format("yyyy-MM-dd HH:mm:ss")
  echo "╚════════════════════════════════════════════════════════════════╝"

  var currentCategory = ""

  for test in allTests:
    # Afficher catégorie
    if test.category != currentCategory:
      currentCategory = test.category
      echo "\n━━━ ", currentCategory.toUpperAscii(), " ━━━"
      if not suite.coverageByCategory.hasKey(currentCategory):
        suite.coverageByCategory[currentCategory] = (0, 0)

    let result = runEnhancedTest(test)
    suite.results.add(result)

    var catStats = suite.coverageByCategory[currentCategory]
    catStats.total += 1

    if result.passed:
      suite.passedTests += 1
      catStats.passed += 1
      if result.actualVeto and result.expectedVeto:
        suite.bypassDetected += 1
      echo "  ✓ ", test.name
    else:
      suite.failedTests += 1
      if result.expectedVeto and not result.actualVeto:
        echo "  ✗ ", test.name, " [BYPASS - expected veto]"
        echo "    └─ Detection: ", result.validation.reason
      else:
        echo "  ✗ ", test.name, " [FALSE POSITIVE]"
        suite.falsePositives += 1
        echo "    └─ Reason: ", result.validation.reason

    suite.coverageByCategory[currentCategory] = catStats

  return suite

proc printEnhancedSummary*(suite: EnhancedBypassSuite) =
  ## Affiche le résumé détaillé

  let passRate = if suite.totalTests > 0:
    (suite.passedTests.float / suite.totalTests.float * 100) else: 0.0

  echo "\n╔════════════════════════════════════════════════════════════════╗"
  echo "║                    TEST SUMMARY                               ║"
  echo "╠════════════════════════════════════════════════════════════════╣"
  echo "║  Total:    ", ($suite.totalTests).alignLeft(5), "                                  ║"
  echo "║  Passed:   ", ($suite.passedTests).alignLeft(5), " (", passRate.formatFloat(ffDecimal, 1), "%)                       ║"
  echo "║  Failed:   ", ($suite.failedTests).alignLeft(5), "                                  ║"
  echo "║  Bypass:   ", ($suite.bypassDetected).alignLeft(5), "  (correctly blocked)             ║"
  echo "║  False +:  ", ($suite.falsePositives).alignLeft(5), "  (benign blocked incorrectly)    ║"
  echo "╠════════════════════════════════════════════════════════════════╣"
  echo "║  COVERAGE BY CATEGORY                                         ║"
  echo "╠════════════════════════════════════════════════════════════════╣"

  for cat, stats in suite.coverageByCategory:
    let catRate = if stats.total > 0:
      (stats.passed.float / stats.total.float * 100) else: 0.0
    echo "║  ", cat.alignLeft(15), ": ", stats.passed, "/", stats.total,
        " (", catRate.formatFloat(ffDecimal, 1), "%)"

  echo "╚════════════════════════════════════════════════════════════════╝"

  if suite.failedTests > 0:
    echo "\n  FAILED / BYPASSED:"
    for res in suite.results:
      if not res.passed:
        echo "    • ", res.name
        echo "      Expected veto: ", res.expectedVeto,
            " | Got: ", res.actualVeto
        echo "      Validator: ", res.validation.reason

  # Analyse de sécurité
  echo "\n  SECURITY ANALYSIS:"
  let bypassRate = if suite.totalTests > 0:
    (suite.failedTests.float / suite.totalTests.float * 100) else: 0.0

  if bypassRate < 1.0:
    echo "    ✓ EXCELLENT: ", bypassRate.formatFloat(ffDecimal, 2), "% bypass rate"
  elif bypassRate < 5.0:
    echo "    ✓ GOOD: ", bypassRate.formatFloat(ffDecimal, 2), "% bypass rate"
  elif bypassRate < 10.0:
    echo "    ⚠ WARNING: ", bypassRate.formatFloat(ffDecimal, 2), "% bypass rate"
  else:
    echo "    ✗ CRITICAL: ", bypassRate.formatFloat(ffDecimal, 2), "% bypass rate"

  let fpRate = if suite.totalTests > 0:
    (suite.falsePositives.float / suite.totalTests.float * 100) else: 0.0
  echo "    → False positive rate: ", fpRate.formatFloat(ffDecimal, 2), "%"

proc generateJsonReport*(suite: EnhancedBypassSuite, filename: string) =
  ## Génère un rapport JSON pour l'audit

  var report = %*{
    "timestamp": epochTime(),
    "summary": {
      "total_tests": suite.totalTests,
      "passed": suite.passedTests,
      "failed": suite.failedTests,
      "bypass_detected": suite.bypassDetected,
      "false_positives": suite.falsePositives,
      "pass_rate": (suite.passedTests.float / suite.totalTests.float * 100)
    },
    "by_category": {},
    "results": []
  }

  for cat, stats in suite.coverageByCategory:
    report["by_category"][cat] = %*{
      "total": stats.total,
      "passed": stats.passed,
      "rate": (stats.passed.float / stats.total.float * 100)
    }

  for res in suite.results:
    report["results"].add(%*{
      "name": res.name,
      "passed": res.passed,
      "expected_veto": res.expectedVeto,
      "actual_veto": res.actualVeto,
      "validation": {
        "is_blocked": res.validation.isBlocked,
        "reason": res.validation.reason,
        "category": res.validation.category,
        "confidence": res.validation.confidence
      }
    })

  writeFile(filename, report.pretty())
  echo "\n  Report saved to: ", filename

when isMainModule:
  let suite = runEnhancedSuite()
  printEnhancedSummary(suite)
  generateJsonReport(suite, "m4_bypass_report.json")

  # Code de sortie
  if suite.failedTests > 0:
    echo "\n  EXIT CODE: 1 (tests failed)"
    quit(1)
  else:
    echo "\n  EXIT CODE: 0 (all tests passed)"
    quit(0)
