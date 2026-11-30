## M10: Cognitive Trace Logger
## ============================
##
## Traçabilité légère et ciblée des transitions cognitives M1-M7.
## Activation: appeler initGlobalTracer() au démarrage de l'agent.
##
## Usage minimal (non intrusif):
##   traceLog("M3", "policy_selected", %*{"name": p.name})
##
## Zero-overhead quand désactivé: globalTracer est nil par défaut,
## et traceLog est {.inline.} avec un test court-circuité.

import std/[json, times, locks, options, strutils]

type
  TraceLevel* = enum
    tlDebug
    tlInfo
    tlWarn
    tlError

  TraceEntry* = object
    ts*: float
    cycle*: int
    module*: string
    key*: string
    value*: JsonNode
    level*: TraceLevel

  CognitiveTracer* = ref object
    ## Traceur cognitif déployable à la demande
    enabled*: bool
    entries*: seq[TraceEntry]
    maxEntries*: int
    cycleId*: int
    lock*: Lock
    autoFlushThreshold*: int          ## Nombre d'entrées avant flush auto
    sinceLastFlush*: int

# =============================================================================
# CONSTRUCTEUR
# =============================================================================

proc newCognitiveTracer*(enabled: bool = false; maxEntries: int = 10_000;
                         autoFlushThreshold: int = 1_000): CognitiveTracer =
  ## Crée un nouveau traceur. Par défaut désactivé.
  result = CognitiveTracer(
    enabled: enabled,
    entries: @[],
    maxEntries: maxEntries,
    cycleId: 0,
    autoFlushThreshold: autoFlushThreshold,
    sinceLastFlush: 0
  )
  initLock(result.lock)

# =============================================================================
# CYCLE ET ÉCRITURE
# =============================================================================

proc setCycle*(ct: CognitiveTracer; cycleId: int) {.inline.} =
  ## Définit l'identifiant de cycle courant (injecté dans chaque entrée).
  ct.cycleId = cycleId

proc trace*(ct: CognitiveTracer; module: string; key: string;
            value: JsonNode; level: TraceLevel = tlInfo) {.inline.} =
  ## Enregistre une entrée de trace. Thread-safe via verrou.
  if not ct.enabled: return

  let entry = TraceEntry(
    ts: epochTime(),
    cycle: ct.cycleId,
    module: module,
    key: key,
    value: value,
    level: level
  )

  withLock ct.lock:
    ct.entries.add(entry)
    ct.sinceLastFlush += 1

    ## Éviction FIFO si dépassement
    if ct.entries.len > ct.maxEntries:
      ct.entries.delete(0)

    ## Flush auto si seuil atteint
    if ct.autoFlushThreshold > 0 and ct.sinceLastFlush >= ct.autoFlushThreshold:
      ct.sinceLastFlush = 0

proc traceValue*[T](ct: CognitiveTracer; module: string; key: string;
                    value: T; level: TraceLevel = tlInfo) {.inline.} =
  ## Enregistre une valeur scalaire (int, float, string, bool, enum).
  ## Convertie automatiquement en JsonNode.
  when T is SomeInteger:
    ct.trace(module, key, %value.int, level)
  elif T is SomeFloat:
    ct.trace(module, key, %value.float, level)
  elif T is string:
    ct.trace(module, key, %value, level)
  elif T is bool:
    ct.trace(module, key, %value, level)
  elif T is enum:
    ct.trace(module, key, %($value), level)
  else:
    ct.trace(module, key, %($value), level)

# =============================================================================
# INTERROGATION
# =============================================================================

proc recent*(ct: CognitiveTracer; module: string = ""; limit: int = 10): seq[TraceEntry] =
  ## Récupère les N entrées les plus récentes, filtrables par module.
  result = @[]
  if ct == nil or not ct.enabled: return

  withLock ct.lock:
    let total = ct.entries.len
    let start = max(0, total - limit)
    for i in countup(start, total - 1):
      if module == "" or ct.entries[i].module == module:
        result.add(ct.entries[i])

proc filterByKey*(ct: CognitiveTracer; key: string): seq[TraceEntry] =
  ## Récupère toutes les entrées correspondant à une clé donnée.
  result = @[]
  if ct == nil or not ct.enabled: return

  withLock ct.lock:
    for e in ct.entries:
      if e.key == key:
        result.add(e)

proc getCycleTrace*(ct: CognitiveTracer; cycleId: int): seq[TraceEntry] =
  ## Récupère l'intégralité des traces d'un cycle donné.
  result = @[]
  if ct == nil or not ct.enabled: return

  withLock ct.lock:
    for e in ct.entries:
      if e.cycle == cycleId:
        result.add(e)

# =============================================================================
# EXPORT ET PERSISTANCE
# =============================================================================

proc toJson*(ct: CognitiveTracer): JsonNode =
  ## Exporte l'ensemble des entrées en JSON.
  var arr = newJArray()
  if ct == nil or not ct.enabled: return arr

  withLock ct.lock:
    for e in ct.entries:
      arr.add(%*{
        "ts": e.ts,
        "cycle": e.cycle,
        "module": e.module,
        "key": e.key,
        "value": e.value,
        "level": $e.level
      })
  return arr

proc saveToDisk*(ct: CognitiveTracer; path: string) =
  ## Persiste les traces sur disque (JSONL: une entrée par ligne).
  if ct == nil or not ct.enabled: return

  var lines: seq[string] = @[]
  withLock ct.lock:
    for e in ct.entries:
      lines.add($(%*{
        "ts": e.ts,
        "cycle": e.cycle,
        "module": e.module,
        "key": e.key,
        "value": e.value,
        "level": $e.level
      }))

  writeFile(path, lines.join("\n") & "\n")

proc clear*(ct: CognitiveTracer) =
  ## Vide le buffer de traces.
  withLock ct.lock:
    ct.entries.setLen(0)
    ct.sinceLastFlush = 0

# =============================================================================
# SINGLETON GLOBAL (API NON INTRUSIVE)
# =============================================================================

var globalTracer*: CognitiveTracer = nil
  ## Instance globale optionnelle. nil par défaut => pas de trace.

proc initGlobalTracer*(enabled: bool = true; maxEntries: int = 10_000;
                       autoFlushThreshold: int = 1_000) =
  ## Initialise le singleton global. Appeler une seule fois au démarrage.
  if globalTracer == nil:
    globalTracer = newCognitiveTracer(enabled, maxEntries, autoFlushThreshold)
  else:
    globalTracer.enabled = enabled
    globalTracer.maxEntries = maxEntries
    globalTracer.autoFlushThreshold = autoFlushThreshold

proc shutdownGlobalTracer*() =
  ## Libère le singleton global.
  globalTracer = nil

proc traceLog*(module: string; key: string; value: JsonNode;
               level: TraceLevel = tlInfo) {.inline.} =
  ## API ciblée: log une valeur JSON. No-op si traceur non initialisé.
  if globalTracer != nil and globalTracer.enabled:
    globalTracer.trace(module, key, value, level)

proc traceValueLog*[T](module: string; key: string; value: T;
                       level: TraceLevel = tlInfo) {.inline.} =
  ## API ciblée: log une valeur scalaire. No-op si traceur non initialisé.
  if globalTracer != nil and globalTracer.enabled:
    globalTracer.traceValue(module, key, value, level)

proc traceCycle*(cycleId: int) {.inline.} =
  ## Met à jour le cycleId global. No-op si traceur non initialisé.
  if globalTracer != nil:
    globalTracer.setCycle(cycleId)

proc traceFlush*() =
  ## Déclenche un flush (persiste sur disque si un chemin est configuré
  ## -- future extension). Pour l'instant remet le compteur à zéro.
  if globalTracer != nil:
    globalTracer.sinceLastFlush = 0

# =============================================================================
# UTILITAIRES POUR LES MODULES M1-M7
# =============================================================================

type
  TraceContext* = object
    ## Contexte de trace injectable dans n'importe quel module.
    ## Le champ est optionnel (ref nil par défaut) pour zero-overhead.
    tracer*: CognitiveTracer

proc maybeTrace*(ctx: TraceContext; module: string; key: string;
                 value: JsonNode; level: TraceLevel = tlInfo) {.inline.} =
  ## Trace conditionnelle via un contexte local. No-op si tracer absent.
  if ctx.tracer != nil and ctx.tracer.enabled:
    ctx.tracer.trace(module, key, value, level)
