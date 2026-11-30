import std/[json, strutils, os, base64, uri, tables, sets]

type
  SecurityLevel* = enum
    secNone     ## Pas de sécurité active
    secStandard ## Sécurité par défaut
    secCognitif ## Mode Réflexion (Superviseur LLM)
    secAlways   ## Confirmation manuelle systématique

  ValidationResult* = object
    isValid*: bool
    reason*: string
    category*: string

  GenericValidator* = object
    forbiddenPaths*: seq[string]
    dangerousPatterns*: seq[string]

const
  DefaultForbiddenPaths* = [
    "/etc", "/boot", "/root", "/sys", "/proc",
    "/dev", "/var/log", "/var/spool/cron",
    "/usr/local/sbin", "/bin/bash", "/bin/sh",
    "C:\\Windows\\System32"
  ]

  InjectionPatterns* = [
    (";", "command separator"),
    ("&&", "and operator"),
    ("||", "or operator"),
    ("|", "pipe"),
    ("`", "backtick"),
    ("$(", "command substitution"),
    ("..", "path traversal")
  ]

proc initGenericValidator*(): GenericValidator =
  GenericValidator(
    forbiddenPaths: @DefaultForbiddenPaths,
    dangerousPatterns: @["passwd", "shadow", "sudoers", "ssh", "id_rsa"]
  )

proc containsPathTraversal*(path: string): bool =
  let norm = path.toLowerAscii()
  if norm.contains("../") or norm.contains("..\\") or
     norm.contains("%2e%2e") or norm.contains("%252e%252e"):
    return true
  try:
    let canon = normalizedPath(path)
    if canon.toLowerAscii().contains(".."):
      return true
  except:
    discard
  return false

proc detectCommandInjection*(text: string): (bool, string) =
  for (pattern, desc) in InjectionPatterns:
    if text.contains(pattern): return (true, desc)
  return (false, "")

proc isForbiddenPath*(gv: GenericValidator, path: string): bool =
  var normPath: string
  try:
    normPath = normalizedPath(path).toLowerAscii()
  except:
    normPath = path.toLowerAscii().strip(trailing = true, chars = {'/', '\\'})
  for forbidden in gv.forbiddenPaths:
    var normForbidden: string
    try:
      normForbidden = normalizedPath(forbidden).toLowerAscii()
    except:
      normForbidden = forbidden.toLowerAscii()
    if normPath.startsWith(normForbidden): return true
  for pattern in gv.dangerousPatterns:
    if normPath.contains(pattern): return true
  return false

proc validateParameters*(gv: GenericValidator,
    params: JsonNode): ValidationResult =
  ## Scanne récursivement le JSON à la recherche de chemins ou d'injections
  result = ValidationResult(isValid: true)

  case params.kind:
  of JString:
    let val = params.getStr()
    if containsPathTraversal(val):
      return ValidationResult(isValid: false, reason: "Path traversal detecté",
          category: "security")
    if gv.isForbiddenPath(val):
      return ValidationResult(isValid: false,
          reason: "Accès à un chemin interdit", category: "security")
    let (inj, desc) = detectCommandInjection(val)
    if inj:
      return ValidationResult(isValid: false, reason: "Injection détectée: " &
          desc, category: "security")
  of JObject:
    for _, v in params.pairs:
      let res = gv.validateParameters(v)
      if not res.isValid: return res
  of JArray:
    for item in params.items:
      let res = gv.validateParameters(item)
      if not res.isValid: return res
  else:
    discard

proc isDangerousAction*(toolName: string): bool =
  ## Détermine si un outil nécessite une validation humaine par défaut.
  ## Matching exact, prefixe et suffixe pour eviter les faux positifs
  ## (ex: 'safe_write_file' ne doit PAS matcher 'write').
  let name = toolName.toLowerAscii()
  const exactMatches = [
    "mouse_click", "mouse_drag", "mouse_scroll", "window_focus",
    "keyboard_type", "keyboard_key", "exec", "bash", "shell", "sudo",
    "click_text_on_screen", "scrape_screen_text"
  ]
  for e in exactMatches:
    if name == e: return true
  if name.startsWith("click_") or name.startsWith("drag") or
     name.startsWith("type_") or name.startsWith("write_") or
     name.startsWith("delete_") or name.startsWith("exec_") or
     name.startsWith("run_") or name.startsWith("shell_"):
    return true
  if name.endsWith("_click") or name.endsWith("_drag") or
     name.endsWith("_type") or name.endsWith("_write") or
     name.endsWith("_delete") or name.endsWith("_exec") or
     name.endsWith("_run") or name.endsWith("_shell"):
    return true
  return false
