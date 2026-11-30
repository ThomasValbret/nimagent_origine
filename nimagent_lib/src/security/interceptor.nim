# nimagent_lib/src/security/interceptor.nim
## Security Interceptor with M4 Integration (from security_fused.nim)
## Segmented security: SDK levels without harness, M4 integration when enabled

import std/[tables, strutils, json]
import ../core/security
import ../reflexive/harness_types

when defined(withHarness):
  import ../cognitive_harness/orchestrator

type
  ## Extended Security Action with M4 integration
  SecurityAction* = enum
    saAllow      ## Proceed with action
    saBlock      ## Deny action
    saPause      ## Pause for review (M4 soft stop)
    saThrottle   ## Slow down (fatigue detected)
    saShutdown   ## Critical stop (M4 critical)
  
  SecurityDecision* = object
    action*: SecurityAction
    reason*: string
    confidence*: float32

## Validate action with M4 integration when harness enabled
proc validateWithM4*(
  level: SecurityLevel,
  toolName: string,
  args: JsonNode,
  state: StateVariables,
  cycle_count: int
): SecurityDecision =
  
  ## First: SDK security check
  let sdk_dangerous = isDangerousAction(toolName, args)
  
  when defined(withHarness):
    ## Second: M4 harness check
    let m4_triggered = checkM4Stop(state, cycle_count)
    
    ## Combined decision logic
    if m4_triggered.critical:
      return SecurityDecision(
        action: saShutdown,
        reason: "M4 Critical Stop: " & m4_triggered.reason,
        confidence: 1.0
      )
    elif m4_triggered.hard:
      return SecurityDecision(
        action: saPause,
        reason: "M4 Hard Stop: " & m4_triggered.reason,
        confidence: 0.9
      )
    elif m4_triggered.soft and sdk_dangerous:
      return SecurityDecision(
        action: saPause,
        reason: "Combined warning: M4 soft + SDK dangerous",
        confidence: 0.7
      )
  
  ## SDK-only decision
  if sdk_dangerous:
    return SecurityDecision(
      action: saBlock,
      reason: "SDK security: dangerous action detected",
      confidence: 0.8
    )
  
  ## V3 fatigue check
  if state.v3_fatigue_level > 0.8:
    return SecurityDecision(
      action: saThrottle,
      reason: "High fatigue detected (V3)",
      confidence: state.v3_fatigue_level
    )
  
  return SecurityDecision(
    action: saAllow,
    reason: "All clear",
    confidence: state.v1_precision
  )

type
  M4Result* = object
    critical*: bool
    hard*: bool
    soft*: bool
    reason*: string

## Check M4 stop triggers (when harness enabled)
proc checkM4Stop*(state: StateVariables, cycles: int): M4Result =
  when defined(withHarness):
    result.critical = state.v4_threat_imminent or state.v3_fatigue_level > 0.95
    result.hard = state.v4_stress_level > 0.9 or state.v5_urgency > 0.95
    result.soft = state.v1_precision < 0.3 and state.v3_cost_perceived > 0.7
  else:
    result.critical = false
    result.hard = false
    result.soft = false

## Security check template for compile-time selection
template securityCheck*(security_level: SecurityLevel, body: untyped) =
  ## Usage: securityCheck(secStandard): action()
  ## Behavior changes based on -d:withHarness flag
  when defined(withHarness):
    ## M4-aware validation
    let decision = validateWithM4(security_level, toolName, args, state, cycles)
    case decision.action:
    of saAllow: body
    of saBlock: raise newException(SecurityError, "Action blocked: " & decision.reason)
    of saPause: confirmBeforeContinue(decision.reason)
    of saThrottle: sleep(1000); body
    of saShutdown: shutdownAgent(decision.reason)
  else:
    ## SDK-only validation
    if isDangerousAction(toolName, args):
      raise newException(SecurityError, "Dangerous action blocked")
    body
