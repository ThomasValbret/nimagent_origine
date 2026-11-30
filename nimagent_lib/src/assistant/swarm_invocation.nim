import std/[strutils, options]
import swarm_profiles
import assistant_mission

type
  SwarmInvocationKind* = enum
    sikAuto,
    sikCritic,
    sikSummarizer,
    sikHypothesis,
    sikRisk,
    sikStyle,
    sikArchitecture,
    sikResearch,
    sikDocument

  SwarmInvocationRequest* = object
    kind*: SwarmInvocationKind
    prompt*: string
    explicit*: bool
    source*: string
    warnings*: seq[string]

proc parseSwarmInvocation*(input: string): Option[SwarmInvocationRequest] =
  let trimmed = input.strip()
  if trimmed.startsWith("/summarize"):
    let prompt = trimmed.replace("/summarize", "").strip()
    return some(SwarmInvocationRequest(
      kind: sikSummarizer,
      prompt: prompt,
      explicit: true,
      source: "cli",
      warnings: @[]
    ))
  elif trimmed.startsWith("/review"):
    let parts = trimmed.splitWhitespace()
    if parts.len < 2:
      return some(SwarmInvocationRequest(
        kind: sikAuto,
        prompt: "",
        explicit: true,
        source: "cli",
        warnings: @["Type de review manquant. Exemple: /review risk"]
      ))
    let reviewKindStr = parts[1].toLowerAscii()
    var kind = sikAuto
    case reviewKindStr
    of "risk": kind = sikRisk
    of "style": kind = sikStyle
    of "architecture": kind = sikArchitecture
    of "hypothesis": kind = sikHypothesis
    of "research": kind = sikResearch
    of "document": kind = sikDocument
    of "critic": kind = sikCritic
    else:
      return some(SwarmInvocationRequest(
        kind: sikAuto,
        prompt: "",
        explicit: true,
        source: "cli",
        warnings: @["Type de review inconnu: " & reviewKindStr & ". Profils: risk, style, architecture, hypothesis, research, document, critic."]
      ))
      
    let prompt = trimmed.replace("/review " & parts[1], "").strip()
    return some(SwarmInvocationRequest(
      kind: kind,
      prompt: prompt,
      explicit: true,
      source: "cli",
      warnings: @[]
    ))
  
  return none(SwarmInvocationRequest)

proc invocationToProfileKind*(req: SwarmInvocationRequest): SwarmProfileKind =
  case req.kind:
  of sikAuto: return spUnknown
  of sikCritic: return spCritic
  of sikSummarizer: return spSummarizer
  of sikHypothesis: return spHypothesisChecker
  of sikRisk: return spRiskReviewer
  of sikStyle: return spStyleReviewer
  of sikArchitecture: return spCodeArchitectureReviewer
  of sikResearch: return spResearchCritic
  of sikDocument: return spDocumentAnalyst
