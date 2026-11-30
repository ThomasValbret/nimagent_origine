
import std/[json, times, strutils]

type
  EpisodeType* = enum
    PatchAttempt,
    CompileError,
    Diagnostic,
    SecurityViolation,
    Success

  HarnessEpisode* = object
    kind*: EpisodeType
    timestamp*: float
    content*: string
    isSuccess*: bool

  EpisodicHarnessMemory* = ref object
    ## Version simplifiée pour le harnais (journal de bord).
    history*: seq[HarnessEpisode]

proc newEpisodicHarnessMemory*(): EpisodicHarnessMemory =
  EpisodicHarnessMemory(history: @[])

proc logEpisode*(mem: EpisodicHarnessMemory, kind: EpisodeType, content: string,
    success: bool) =
  let ep = HarnessEpisode(
    kind: kind,
    timestamp: epochTime(),
    content: content,
    isSuccess: success
  )
  mem.history.add(ep)

proc getRecentFailures*(mem: EpisodicHarnessMemory): seq[HarnessEpisode] =
  result = @[]
  for ep in mem.history:
    if not ep.isSuccess: result.add(ep)

proc saveMemory*(mem: EpisodicHarnessMemory, filepath: string) =
  var arr = newJArray()
  for ep in mem.history:
    arr.add(%*{
      "kind": $ep.kind,
      "timestamp": ep.timestamp,
      "content": ep.content,
      "isSuccess": ep.isSuccess
    })
  writeFile(filepath, $arr)

proc loadMemory*(filepath: string): EpisodicHarnessMemory =
  result = newEpisodicHarnessMemory()
  try:
    let j = parseJson(readFile(filepath))
    for item in j:
      result.history.add(HarnessEpisode(
        kind: parseEnum[EpisodeType](item["kind"].getStr()),
        timestamp: item["timestamp"].getFloat(),
        content: item["content"].getStr(),
        isSuccess: item["isSuccess"].getBool()
      ))
  except CatchableError as e:
    echo "[Harness M6] Nouvelle mémoire épisodique initialisée (" & e.msg & ")"
