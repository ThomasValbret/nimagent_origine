## Mission Tools
## =============
## Outils builtin permettant a l'agent de gerer ses propres missions.
## L'agent s'auto-attribue des taches qu'il executera en autonomie.
##
## Usage:
##   import nimagent/tools/builtin/mission_tool
##   registerMissionTools(agent, engine)
##
## Design: pas de threadvar, pas de table globale. L'engine est capture
## directement dans les closures des outils.

import std/[json, strutils, sequtils]
import ../../autonomous_harness/autonomy_engine
import ../../autonomous_harness/mission_manager
import ../../utils/async_compat
import ../../utils/json_compat
import ../../agent
import ../registry

proc registerMissionTools*(agent: Agent; engine: AutonomyEngine) =
  ## Enregistre les outils de mission dans le registry de l'agent.
  ## Silencieux si autonomyEnabled est false.
  if not agent.config.autonomyEnabled:
    return

  # ─── add_mission ───
  agent.tools.register(Tool(
    name: "add_mission",
    description: "Ajoute une mission long terme a executer. " &
                 "Arguments: objective (string, requis), context (string, optionnel), " &
                 "priority (string: low/normal/high/critical, default: normal), " &
                 "recurrence (string: once/intervalMinutes/intervalHours/daily/onBoot, default: once), " &
                 "intervalMinutes (int, default: 0), tags (array of strings, optionnel). " &
                 "L'agent s'auto-attribue la mission et l'execute des que possible.",
    schema: %*{
      "type": "object",
      "properties": {
        "objective": {"type": "string", "description": "But de la mission"},
        "context": {"type": "string", "description": "Contexte additionnel"},
        "priority": {"type": "string", "enum": ["low", "normal", "high", "critical"]},
        "recurrence": {"type": "string", "enum": ["once", "intervalMinutes", "intervalHours", "daily", "onBoot"]},
        "intervalMinutes": {"type": "integer", "description": "Intervalle en minutes pour les recurrences"},
        "tags": {"type": "array", "items": {"type": "string"}, "description": "Tags de mission"}
      },
      "required": ["objective"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let objective = args{"objective"}.getStr("")
      if objective.len == 0:
        return ToolResult(status: tsError, data: "Error: objective is required", metadata: nil)
      let ctx = args{"context"}.getStr("")
      let prioStr = args{"priority"}.getStr("normal").toLowerAscii()
      let recStr = args{"recurrence"}.getStr("once").toLowerAscii()
      let interval = args{"intervalMinutes"}.getInt(0)
      let tagsArr = if args.hasKey("tags") and args{"tags"}.kind == JArray:
                      args{"tags"}.mapIt(it.getStr())
                    else:
                      @[]

      let priority = case prioStr:
        of "low": mpLow
        of "high": mpHigh
        of "critical": mpCritical
        else: mpNormal

      let recurrence = case recStr:
        of "intervalminutes": mrIntervalMinutes
        of "intervalhours": mrIntervalHours
        of "daily": mrDaily
        of "onboot": mrOnBoot
        else: mrOnce

      let id = engine.addMission(objective, ctx, priority, recurrence, interval, tags = tagsArr)
      return ToolResult(status: tsSuccess, data: "Mission ajoutee: " & objective & " (id=" & id & ", priority=" & prioStr & ")", metadata: nil)
  ))

  # ─── add_mission_from_template ───
  agent.tools.register(Tool(
    name: "add_mission_from_template",
    description: "Cree une mission a partir d'un template predefini. " &
                 "Templates disponibles: code, research, monitor, review. " &
                 "Arguments: templateId (string, requis), objective (string, requis), " &
                 "context (string, optionnel), tags (array of strings, optionnel).",
    schema: %*{
      "type": "object",
      "properties": {
        "templateId": {"type": "string", "enum": ["code", "research", "monitor", "review"], "description": "ID du template"},
        "objective": {"type": "string", "description": "But de la mission"},
        "context": {"type": "string", "description": "Contexte additionnel"},
        "tags": {"type": "array", "items": {"type": "string"}}
      },
      "required": ["templateId", "objective"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let templateId = args{"templateId"}.getStr("")
      let objective = args{"objective"}.getStr("")
      if templateId.len == 0 or objective.len == 0:
        return ToolResult(status: tsError, data: "Error: templateId and objective are required", metadata: nil)
      let ctx = args{"context"}.getStr("")
      let tagsArr = if args.hasKey("tags") and args{"tags"}.kind == JArray:
                      args{"tags"}.mapIt(it.getStr())
                    else:
                      @[]
      let id = engine.addMissionFromTemplate(templateId, objective, ctx, tags = tagsArr)
      return ToolResult(status: tsSuccess, data: "Mission creee depuis template '" & templateId & "': " & objective & " (id=" & id & ")", metadata: nil)
  ))

  # ─── list_missions ───
  agent.tools.register(Tool(
    name: "list_missions",
    description: "Liste toutes les missions actives et leur statut.",
    schema: %*{"type": "object", "properties": {}, "required": []},
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      return ToolResult(status: tsSuccess, data: engine.getMissionSummary(), metadata: nil)
  ))

  # ─── remove_mission ───
  agent.tools.register(Tool(
    name: "remove_mission",
    description: "Supprime une mission par son ID.",
    schema: %*{
      "type": "object",
      "properties": {"mission_id": {"type": "string", "description": "ID de la mission a supprimer"}},
      "required": ["mission_id"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let id = args{"mission_id"}.getStr("")
      if id.len == 0:
        return ToolResult(status: tsError, data: "Error: mission_id is required", metadata: nil)
      engine.removeMission(id)
      return ToolResult(status: tsSuccess, data: "Mission supprimee: " & id, metadata: nil)
  ))

  # ─── pause_mission ───
  agent.tools.register(Tool(
    name: "pause_mission",
    description: "Met en pause une mission specifique par son ID.",
    schema: %*{
      "type": "object",
      "properties": {"mission_id": {"type": "string", "description": "ID de la mission a mettre en pause"}},
      "required": ["mission_id"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let id = args{"mission_id"}.getStr("")
      if id.len == 0:
        return ToolResult(status: tsError, data: "Error: mission_id is required", metadata: nil)
      let ok = engine.pauseMission(id)
      return if ok: ToolResult(status: tsSuccess, data: "Mission en pause: " & id, metadata: nil) else: ToolResult(status: tsError, data: "Mission non trouvee: " & id, metadata: nil)
  ))

  # ─── resume_mission ───
  agent.tools.register(Tool(
    name: "resume_mission",
    description: "Reprend une mission specifique mise en pause.",
    schema: %*{
      "type": "object",
      "properties": {"mission_id": {"type": "string", "description": "ID de la mission a reprendre"}},
      "required": ["mission_id"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let id = args{"mission_id"}.getStr("")
      if id.len == 0:
        return ToolResult(status: tsError, data: "Error: mission_id is required", metadata: nil)
      let ok = engine.resumeMission(id)
      return if ok: ToolResult(status: tsSuccess, data: "Mission reprise: " & id, metadata: nil) else: ToolResult(status: tsError, data: "Mission non trouvee: " & id, metadata: nil)
  ))

  # ─── retry_mission ───
  agent.tools.register(Tool(
    name: "retry_mission",
    description: "Reinitialise une mission echouee pour la relancer depuis le debut.",
    schema: %*{
      "type": "object",
      "properties": {"mission_id": {"type": "string", "description": "ID de la mission a relancer"}},
      "required": ["mission_id"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let id = args{"mission_id"}.getStr("")
      if id.len == 0:
        return ToolResult(status: tsError, data: "Error: mission_id is required", metadata: nil)
      let ok = engine.retryMission(id)
      return if ok: ToolResult(status: tsSuccess, data: "Mission relancee: " & id, metadata: nil) else: ToolResult(status: tsError, data: "Mission non trouvee ou non echouee: " & id, metadata: nil)
  ))

  # ─── skip_step ───
  agent.tools.register(Tool(
    name: "skip_step",
    description: "Ignore une etape specifique dans une mission.",
    schema: %*{
      "type": "object",
      "properties": {
        "mission_id": {"type": "string", "description": "ID de la mission"},
        "step_id": {"type": "string", "description": "ID de l'etape a ignorer"}
      },
      "required": ["mission_id", "step_id"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let missionId = args{"mission_id"}.getStr("")
      let stepId = args{"step_id"}.getStr("")
      if missionId.len == 0 or stepId.len == 0:
        return ToolResult(status: tsError, data: "Error: mission_id and step_id are required", metadata: nil)
      let ok = engine.skipStep(missionId, stepId)
      return if ok: ToolResult(status: tsSuccess, data: "Etape ignoree: " & stepId, metadata: nil) else: ToolResult(status: tsError, data: "Etape ou mission non trouvee", metadata: nil)
  ))

  # ─── retry_step ───
  agent.tools.register(Tool(
    name: "retry_step",
    description: "Force une etape a etre reexecutee (reinitialise son statut).",
    schema: %*{
      "type": "object",
      "properties": {
        "mission_id": {"type": "string", "description": "ID de la mission"},
        "step_id": {"type": "string", "description": "ID de l'etape a reexecuter"}
      },
      "required": ["mission_id", "step_id"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let missionId = args{"mission_id"}.getStr("")
      let stepId = args{"step_id"}.getStr("")
      if missionId.len == 0 or stepId.len == 0:
        return ToolResult(status: tsError, data: "Error: mission_id and step_id are required", metadata: nil)
      let ok = engine.retryStep(missionId, stepId)
      return if ok: ToolResult(status: tsSuccess, data: "Etape reinitialisee: " & stepId, metadata: nil) else: ToolResult(status: tsError, data: "Etape ou mission non trouvee", metadata: nil)
  ))

  # ─── list_mission_templates ───
  agent.tools.register(Tool(
    name: "list_mission_templates",
    description: "Liste les templates de missions predefinis disponibles.",
    schema: %*{"type": "object", "properties": {}, "required": []},
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let templates = engine.listTemplates()
      var arr = newJArray()
      for t in templates:
        arr.add(%*{"id": t.id, "name": t.name, "description": t.description})
      return ToolResult(status: tsSuccess, data: $arr, metadata: nil)
  ))

  # ─── pause_autonomy ───
  agent.tools.register(Tool(
    name: "pause_autonomy",
    description: "Met en pause la boucle autonome globale de l'agent (pas une mission specifique).",
    schema: %*{"type": "object", "properties": {}, "required": []},
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      engine.pause()
      return ToolResult(status: tsSuccess, data: "Autonomie mise en pause.", metadata: nil)
  ))

  # ─── resume_autonomy ───
  agent.tools.register(Tool(
    name: "resume_autonomy",
    description: "Reprend la boucle autonome globale de l'agent.",
    schema: %*{"type": "object", "properties": {}, "required": []},
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      engine.resume()
      return ToolResult(status: tsSuccess, data: "Autonomie reprise.", metadata: nil)
  ))

  # ─── autonomy_status ───
  agent.tools.register(Tool(
    name: "autonomy_status",
    description: "Retourne le statut complet de l'autonomie (mode, missions, cycles, templates).",
    schema: %*{"type": "object", "properties": {}, "required": []},
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      return ToolResult(status: tsSuccess, data: $engine.getStatus(), metadata: nil)
  ))
