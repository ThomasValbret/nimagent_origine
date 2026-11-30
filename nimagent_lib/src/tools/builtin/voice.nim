## Voice Tool
## Transcribes audio files to text using OpenAI Whisper (local).

import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/[osproc, os, strutils, streams]

llmTool "Transcribe an audio file to text using OpenAI Whisper (local). Defaults to French language and small model.":
  proc captureVoice*(path: string = "/tmp/recording.wav", language: string = "fr", model: string = "small"): Future[string] {.async.} =
    let p = startProcess("whisper", args = @[path, "--model", model, "--language", language, "--output_format", "txt"], options = {poStdErrToStdOut, poUsePath})
    let output = p.outputStream.readAll()
    let exitCode = p.waitForExit()
    p.close()
    if exitCode != 0: return "Whisper error: " & output
    let txtPath = path.changeFileExt("txt")
    if fileExists(txtPath): return readFile(txtPath)
    return output
