
import std/[json, times]

type
  TraceStep* = object
    timestamp*: float
    action*: string
    observation*: string
    result*: string

  MemoryReplay* = ref object
    ## Permet d'indexer et de rejouer des séquences d'actions.
    currentTrace*: seq[TraceStep]
    archives*: seq[seq[TraceStep]]

proc newMemoryReplay*(): MemoryReplay =
  MemoryReplay(currentTrace: @[], archives: @[])

proc recordStep*(replay: MemoryReplay, action, obs, res: string) =
  let step = TraceStep(
    timestamp: epochTime(),
    action: action,
    observation: obs,
    result: res
  )
  replay.currentTrace.add(step)

proc commitTrace*(replay: MemoryReplay) =
  ## Archive la séquence actuelle et réinitialise la trace.
  if replay.currentTrace.len > 0:
    replay.archives.add(replay.currentTrace)
    replay.currentTrace = @[]

proc getLastTrace*(replay: MemoryReplay): seq[TraceStep] =
  if replay.archives.len > 0:
    return replay.archives[^1]
  return @[]
