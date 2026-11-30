## Companion Tools
## =============
## Outils intégrés pour le super-agent compagnon :
## analyse de communication, rédaction assistée, journal, rappels.

import std/[json, strutils, times, tables]
import ../../companion/[communication_analyzer, draft_assistant, journal_manager, companion]
import ../../tools/registry
import ../../tools/permissions
import ../../utils/async_compat
import ../../utils/json_compat

# ─── État partagé (thread-local) ───

var companionSession*: CompanionSession
var companionToolkit*: CompanionToolkit
var companionInit* = false

proc ensureCompanionInit() =
  if not companionInit:
    companionSession = newCompanionSession()
    companionToolkit = newCompanionToolkit()
    companionInit = true

# ─── Helpers JSON ───

proc okJson(id: int64, status: string): string =
  pretty(%*{"id": %id, "status": %status})

proc errJson(msg: string): string =
  pretty(%*{"error": %msg})

# ─── Outil : Analyse de communication ───

proc toolAnalyzeCommunication(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let text = args{"text"}.getStr("")
  if text.len == 0:
    return ToolResult(status: tsError, data: errJson("Champ 'text' requis"), metadata: nil)

  let analysis = analyzeText(text)
  return ToolResult(status: tsSuccess, data: analysis.toJson().pretty, metadata: nil)

# ─── Outil : Génération de brouillons ───

proc toolGenerateDrafts(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let text = args{"text"}.getStr("")
  let intent = args{"intent"}.getStr("")
  let toneStr = args{"tone"}.getStr("neutral")

  if text.len == 0:
    return ToolResult(status: tsError, data: errJson("Champ 'text' requis"), metadata: nil)

  var tone = dtNeutral
  case toneStr.toLowerAscii():
    of "formal": tone = dtFormal
    of "neutral": tone = dtNeutral
    of "warm": tone = dtWarm
    of "minimal": tone = dtMinimal
    of "structured": tone = dtStructured
    else: tone = dtNeutral

  let drafts = companionSession.analyzeAndDraft(text, intent, tone)
  return ToolResult(status: tsSuccess, data: drafts.toJson().pretty, metadata: nil)

# ─── Outil : Ajout journal ───

proc toolAddJournalEntry(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let entryType = args{"entry_type"}.getStr("observation")
  let category = args{"category"}.getStr("general")
  let title = args{"title"}.getStr("")
  let content = args{"content"}.getStr("")

  if title.len == 0:
    return ToolResult(status: tsError, data: errJson("Champ 'title' requis"), metadata: nil)

  var entry = JournalEntry(
    entryType: jetObservation,
    category: category,
    title: title,
    content: content,
    tags: @[],
    metadata: %*{}
  )

  case entryType.toLowerAscii():
    of "observation": entry.entryType = jetObservation
    of "interaction": entry.entryType = jetInteraction
    of "decision": entry.entryType = jetDecision
    of "reflection": entry.entryType = jetReflection
    of "milestone": entry.entryType = jetMilestone
    else: discard

  if args.hasKey("tags") and args{"tags"}.kind == JArray:
    for t in args{"tags"}:
      entry.tags.add(t.getStr(""))

  if args.hasKey("mood"):
    entry.mood = args{"mood"}.getInt(0)
  if args.hasKey("energy"):
    entry.energy = args{"energy"}.getInt(3)

  let id = companionSession.journal.addEntry(entry)
  return ToolResult(status: tsSuccess, data: okJson(id, "created"), metadata: nil)

# ─── Outil : Stats journal ───

proc toolGetJournalStats(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let days = args{"days"}.getInt(7)
  let stats = companionSession.journal.getStats(days)

  var byType = newJObject()
  for t, c in stats.entriesByType:
    byType[$t] = %c

  var byCategory = newJObject()
  for c, n in pairs(stats.entriesByCategory):
    byCategory[c] = %n

  var tagsArr = newJArray()
  for t in stats.mostFrequentTags:
    tagsArr.add(%*{"tag": %t.tag, "count": %t.count})

  var res = newJObject()
  res["total_entries"] = %stats.totalEntries
  res["average_mood"] = %stats.averageMood
  res["average_energy"] = %stats.averageEnergy
  res["streak_days"] = %stats.streakDays
  res["by_type"] = byType
  res["by_category"] = byCategory
  res["top_tags"] = tagsArr
  return ToolResult(status: tsSuccess, data: pretty(res), metadata: nil)

# ─── Outil : Recherche journal ───

proc toolSearchJournal(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  var filter = JournalFilter()

  if args.hasKey("categories") and args{"categories"}.kind == JArray:
    for c in args{"categories"}:
      filter.categories.add(c.getStr(""))

  if args.hasKey("tags") and args{"tags"}.kind == JArray:
    for t in args{"tags"}:
      filter.tags.add(t.getStr(""))

  if args.hasKey("query"):
    filter.searchQuery = args{"query"}.getStr("")

  let entries = companionSession.journal.search(filter)
  var arr = newJArray()
  for e in entries:
    arr.add(%*{
      "id": %e.id,
      "type": %($e.entryType),
      "date": %e.date.format("yyyy-MM-dd HH:mm:ss"),
      "category": %e.category,
      "title": %e.title,
      "content": %e.content,
      "tags": %e.tags,
      "mood": %e.mood,
      "energy": %e.energy
    })
  var res = newJObject()
  res["entries"] = arr
  res["count"] = %arr.len
  return ToolResult(status: tsSuccess, data: pretty(res), metadata: nil)

# ─── Outil : Rappels ───

proc toolAddReminder(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let title = args{"title"}.getStr("")
  let dueStr = args{"due_at"}.getStr("")
  let category = args{"category"}.getStr("general")
  let priority = args{"priority"}.getInt(3)

  if title.len == 0 or dueStr.len == 0:
    return ToolResult(status: tsError, data: errJson("Champs 'title' et 'due_at' requis (format yyyy-MM-dd HH:mm)"), metadata: nil)

  let dueAt = parse(dueStr, "yyyy-MM-dd HH:mm")
  let id = companionToolkit.addReminder(title, dueAt, category, priority)
  return ToolResult(status: tsSuccess, data: okJson(id, "reminder_created"), metadata: nil)

proc toolListReminders(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let active = companionToolkit.listActiveReminders()
  var arr = newJArray()
  for r in active:
    arr.add(%*{
      "id": %r.id,
      "title": %r.title,
      "due_at": %r.dueAt.format("yyyy-MM-dd HH:mm:ss"),
      "category": %r.category,
      "priority": %r.priority,
      "done": %r.done
    })
  var res = newJObject()
  res["reminders"] = arr
  res["count"] = %arr.len
  return ToolResult(status: tsSuccess, data: pretty(res), metadata: nil)

# ─── Outil : Analyse contextuelle (skill YAML/JSON) ───

proc toolAnalyzeWithContext(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let text = args{"text"}.getStr("")
  let context = args{"context"}.getStr("")
  let maxRisk = args{"max_risk"}.getInt(2)

  if text.len == 0:
    return ToolResult(status: tsError, data: errJson("Champ 'text' requis"), metadata: nil)
  if context.len == 0:
    return ToolResult(status: tsError, data: errJson("Champ 'context' requis (ex: tech, medical, family_meal)"), metadata: nil)

  let analysis = companionSession.analyzeWithContext(text, context, maxRisk)
  return ToolResult(status: tsSuccess, data: analysis.toJson().pretty, metadata: nil)

proc toolListContexts(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let contexts = companionToolkit.listAvailableContexts()
  var arr = newJArray()
  for c in contexts:
    arr.add(%c)
  var res = newJObject()
  res["contexts"] = arr
  res["count"] = %arr.len
  return ToolResult(status: tsSuccess, data: pretty(res), metadata: nil)

proc toolGetSkillOptions(args: JsonNode): Future[ToolResult] {.async.} =
  ensureCompanionInit()
  let context = args{"context"}.getStr("")
  let maxRisk = args{"max_risk"}.getInt(2)

  if context.len == 0:
    return ToolResult(status: tsError, data: errJson("Champ 'context' requis"), metadata: nil)

  let options = companionToolkit.getSkillOptions(context, maxRisk)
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
  return ToolResult(status: tsSuccess, data: pretty(res), metadata: nil)

# ─── Enregistrement ───

proc registerCompanionTools*(reg: ToolRegistry) =
  reg.register(Tool(
    name: "analyze_communication",
    description: "Analyse un texte pour détecter les patterns de communication (ambiguïté, double bind, report, etc.)",
    schema: %*{ "text": { "type": "string", "description": "Texte à analyser" } },
    permissions: defaultSafePermissions(),
    action: toolAnalyzeCommunication
  ))
  reg.register(Tool(
    name: "generate_drafts",
    description: "Génère plusieurs brouillons de réponse à un message reçu",
    schema: %*{
      "text": { "type": "string", "description": "Texte reçu" },
      "intent": { "type": "string", "description": "Ce que l'utilisateur veut communiquer" },
      "tone": { "type": "string", "description": "formal | neutral | warm | minimal | structured" }
    },
    permissions: defaultSafePermissions(),
    action: toolGenerateDrafts
  ))
  reg.register(Tool(
    name: "add_journal_entry",
    description: "Ajoute une entrée au journal structuré",
    schema: %*{
      "entry_type": { "type": "string", "description": "observation | interaction | decision | reflection | milestone" },
      "category": { "type": "string" },
      "title": { "type": "string" },
      "content": { "type": "string" },
      "tags": { "type": "array", "items": { "type": "string" } },
      "mood": { "type": "integer" },
      "energy": { "type": "integer" }
    },
    permissions: defaultSafePermissions(),
    action: toolAddJournalEntry
  ))
  reg.register(Tool(
    name: "get_journal_stats",
    description: "Statistiques du journal sur N jours",
    schema: %*{ "days": { "type": "integer", "default": 7 } },
    permissions: defaultSafePermissions(),
    action: toolGetJournalStats
  ))
  reg.register(Tool(
    name: "search_journal",
    description: "Recherche dans le journal avec filtres",
    schema: %*{
      "categories": { "type": "array", "items": { "type": "string" } },
      "tags": { "type": "array", "items": { "type": "string" } },
      "query": { "type": "string" }
    },
    permissions: defaultSafePermissions(),
    action: toolSearchJournal
  ))
  reg.register(Tool(
    name: "add_reminder",
    description: "Ajoute un rappel avec date et priorité",
    schema: %*{
      "title": { "type": "string" },
      "due_at": { "type": "string", "description": "Format yyyy-MM-dd HH:mm" },
      "category": { "type": "string", "default": "general" },
      "priority": { "type": "integer", "default": 3 }
    },
    permissions: defaultSafePermissions(),
    action: toolAddReminder
  ))
  reg.register(Tool(
    name: "list_reminders",
    description: "Liste les rappels actifs",
    schema: %*{},
    permissions: defaultSafePermissions(),
    action: toolListReminders
  ))
  reg.register(Tool(
    name: "analyze_with_context",
    description: "Analyse un texte avec un contexte professionnel ou social spécifique (skills YAML/JSON)",
    schema: %*{
      "text": {"type": "string", "description": "Texte à analyser"},
      "context": {"type": "string", "description": "Nom du contexte (ex: tech, medical, family_meal, afterwork)"},
      "max_risk": {"type": "integer", "default": 2, "description": "Niveau de risque maximal des options à suggérer (0-2)"}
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
