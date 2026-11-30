import std/tables
## SSE log streamer for semantic-pointer
## Watches logs/ directory and emits Server-Sent Events.

import std/[os, times, json, strutils, asyncdispatch, asyncfile]

type
  LogWatcher* = ref object
    logDir*: string
    lastSizes*: Table[string, int]

proc newLogWatcher*(logDir: string = "logs"): LogWatcher =
  result = LogWatcher(
    logDir: logDir,
    lastSizes: initTable[string, int]()
  )
  if not dirExists(logDir):
    createDir(logDir)

proc readNewLines*(w: LogWatcher; filepath: string): seq[string] =
  ## Reads only new lines since last check.
  if not fileExists(filepath): return
  let currentSize = getFileSize(filepath).int
  let lastSize = w.lastSizes.getOrDefault(filepath, 0)
  if currentSize <= lastSize:
    w.lastSizes[filepath] = currentSize
    return
  let f = open(filepath, fmRead)
  defer: f.close()
  if lastSize > 0:
    f.setFilePos(lastSize)
  var line: string
  while f.readLine(line):
    result.add(line)
  w.lastSizes[filepath] = currentSize

proc scanAllLogs*(w: LogWatcher): seq[JsonNode] =
  ## Scans all log files and returns new entries as JSON.
  for kind, path in walkDir(w.logDir):
    if kind == pcFile and path.endsWith(".log"):
      let lines = w.readNewLines(path)
      for line in lines:
        let agentName = splitFile(path).name
        result.add(%*{
          "agent": agentName,
          "timestamp": epochTime(),
          "message": line
        })

proc formatSSE*(entries: seq[JsonNode]): string =
  ## Formats entries as SSE data blocks.
  result = ""
  for entry in entries:
    result.add("data: " & $entry & "\n\n")

proc streamLogsForever*(w: LogWatcher; sendChunk: proc(chunk: string)) {.async.} =
  ## Continuously streams new log lines via SSE.
  while true:
    let entries = w.scanAllLogs()
    if entries.len > 0:
      sendChunk(formatSSE(entries))
    await sleepAsync(1000)
