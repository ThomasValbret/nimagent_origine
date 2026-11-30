## NeuroA Tools
## ============
## Outils intégrés pour l'aide à la communication neuro-atypique :
## décodage littéral, évaluation d'hypothèses, lecteur de réception,
## synthèse d'options.

import std/[json, strutils]
import ../../companion/[literal_decoder, nt_certainty, reception_reader, option_synthesizer, neuroa]
import ../../tools/registry
import ../../tools/permissions
import ../../utils/async_compat
import ../../utils/json_compat

# ─── État partagé ───

var neuroaSession*: NeuroASession
var neuroaInit* = false

proc ensureNeuroaInit() =
  if not neuroaInit:
    neuroaSession = newNeuroASession()
    neuroaInit = true

# ─── Outil : Décodeur littéral ───

proc toolDecodeLiteral(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let text = args{"text"}.getStr("")
  if text.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'text' requis"}), metadata: nil)

  let decoded = neuroaSession.decodeLiteral(text)
  return ToolResult(status: tsSuccess, data: decoded.toJson().pretty, metadata: nil)

# ─── Outil : Évaluation des hypothèses ───

proc toolEvaluateHypotheses(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let text = args{"text"}.getStr("")
  if text.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'text' requis"}), metadata: nil)

  let cert = neuroaSession.evaluateHypotheses(text)
  return ToolResult(status: tsSuccess, data: cert.toJson().pretty, metadata: nil)

# ─── Outil : Lecteur de réception ───

proc toolReadReception(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let text = args{"text"}.getStr("")
  if text.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'text' requis"}), metadata: nil)

  let read = neuroaSession.readReception(text)
  return ToolResult(status: tsSuccess, data: read.toJson().pretty, metadata: nil)

# ─── Outil : Synthèse d'options ───

proc toolSynthesizeOptions(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let context = args{"context"}.getStr("")
  let urgency = args{"urgency"}.getInt(2)
  let riskTolerance = args{"risk_tolerance"}.getInt(1)

  if context.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'context' requis"}), metadata: nil)

  let opts = neuroaSession.getOptions(context)
  return ToolResult(status: tsSuccess, data: opts.toJson().pretty, metadata: nil)

# ─── Outil : Pipeline complet ───

proc toolNeuroaPipeline(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let receivedText = args{"received_text"}.getStr("")
  let ownText = args{"own_text"}.getStr("")
  let userIntent = args{"user_intent"}.getStr("")

  if receivedText.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'received_text' requis"}), metadata: nil)

  let res = neuroaSession.fullPipeline(receivedText, ownText, userIntent)
  return ToolResult(status: tsSuccess, data: res.pretty, metadata: nil)

# ─── Outil : Analyse contextuelle ───

proc toolAnalyzeWithContext(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let text = args{"text"}.getStr("")
  let context = args{"context"}.getStr("")
  let maxRisk = args{"max_risk"}.getInt(2)

  if text.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'text' requis"}), metadata: nil)
  if context.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'context' requis (ex: tech, medical, family_meal)"}), metadata: nil)

  let analysis = neuroaSession.analyzeWithContext(text, context, maxRisk)
  return ToolResult(status: tsSuccess, data: analysis.toJson().pretty, metadata: nil)

proc toolListContexts(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let contexts = neuroaSession.listAvailableContexts()
  var arr = newJArray()
  for c in contexts:
    arr.add(%c)
  var res = newJObject()
  res["contexts"] = arr
  res["count"] = %arr.len
  return ToolResult(status: tsSuccess, data: res.pretty, metadata: nil)

proc toolGetSkillOptions(args: JsonNode): Future[ToolResult] {.async.} =
  ensureNeuroaInit()
  let context = args{"context"}.getStr("")
  let maxRisk = args{"max_risk"}.getInt(2)

  if context.len == 0:
    return ToolResult(status: tsError, data: pretty(%*{"error": "Champ 'context' requis"}), metadata: nil)

  let options = neuroaSession.suggestOptionsForContext(context, maxRisk)
  var arr = newJArray()
  for o in options:
    arr.add(%*{
      "id": %o.id,
      "label": %o.label,
      "action": %o.action,
      "risk": %o.risk,
      "benefit": %o.benefit,
      "when": %o.whenText
    })
  var res = newJObject()
  res["options"] = arr
  res["count"] = %arr.len
  return ToolResult(status: tsSuccess, data: res.pretty, metadata: nil)

# ─── Enregistrement ───

proc registerNeuroaTools*(reg: ToolRegistry) =
  reg.register(Tool(
    name: "decode_literal",
    description: "Décode un texte : ce qui est dit vs ce qui est fait concrètement (patterns institutionnels)",
    schema: %*{"text": {"type": "string", "description": "Texte à décoder"}},
    permissions: defaultSafePermissions(),
    action: toolDecodeLiteral
  ))
  reg.register(Tool(
    name: "evaluate_hypotheses",
    description: "Évalue les hypothèses possibles sur une situation (peur réelle, humiliation structurelle, etc.)",
    schema: %*{"text": {"type": "string", "description": "Texte à évaluer"}},
    permissions: defaultSafePermissions(),
    action: toolEvaluateHypotheses
  ))
  reg.register(Tool(
    name: "read_reception",
    description: "Analyse phrase par phrase ce que ton propre texte fait institutionnellement",
    schema: %*{"text": {"type": "string", "description": "Ton texte à analyser"}},
    permissions: defaultSafePermissions(),
    action: toolReadReception
  ))
  reg.register(Tool(
    name: "synthesize_options",
    description: "Synthétise un menu d'options d'action avec évaluation risque/bénéfice",
    schema: %*{
      "context": {"type": "string", "description": "Description de la situation"},
      "urgency": {"type": "integer", "default": 2, "description": "1=faible, 2=modérée, 3=critique"},
      "risk_tolerance": {"type": "integer", "default": 1, "description": "0=nulle, 1=faible, 2=modérée, 3=élevée"}
    },
    permissions: defaultSafePermissions(),
    action: toolSynthesizeOptions
  ))
  reg.register(Tool(
    name: "neuroa_pipeline",
    description: "Pipeline complet NeuroA : analyse du texte reçu + options + brouillons",
    schema: %*{
      "received_text": {"type": "string", "description": "Texte reçu à analyser"},
      "own_text": {"type": "string", "description": "Ton texte de réponse (optionnel)"},
      "user_intent": {"type": "string", "description": "Ce que tu veux communiquer"}
    },
    permissions: defaultSafePermissions(),
    action: toolNeuroaPipeline
  ))
  reg.register(Tool(
    name: "analyze_with_context",
    description: "Analyse un texte avec un contexte professionnel ou social spécifique (skills YAML/JSON)",
    schema: %*{
      "text": {"type": "string", "description": "Texte à analyser"},
      "context": {"type": "string", "description": "Nom du contexte (ex: tech, medical, family_meal)"},
      "max_risk": {"type": "integer", "default": 2, "description": "Niveau de risque maximal des options"}
    },
    permissions: defaultSafePermissions(),
    action: toolAnalyzeWithContext
  ))
  reg.register(Tool(
    name: "list_contexts",
    description: "Liste tous les contextes (skills) disponibles",
    schema: %*{},
    permissions: defaultSafePermissions(),
    action: toolListContexts
  ))
  reg.register(Tool(
    name: "get_skill_options",
    description: "Retourne les options suggérées pour un contexte donné",
    schema: %*{
      "context": {"type": "string", "description": "Nom du contexte"},
      "max_risk": {"type": "integer", "default": 2}
    },
    permissions: defaultSafePermissions(),
    action: toolGetSkillOptions
  ))
