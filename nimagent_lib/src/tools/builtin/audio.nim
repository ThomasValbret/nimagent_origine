## Audio Tool - Local TTS
## Allows the agent to speak using local TTS.

import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/osproc
import std/strutils
import std/streams

llmTool "Speaks the provided text out loud to the user using a local Text-to-Speech engine. Use this when you want to verbally communicate a message.":
  proc speakMessage(text: string): Future[string] {.async.} =
    ## Speaks the text using default system TTS
    if text.len == 0:
      return "Error: no text provided to speak."
    
    # Commandes par défaut selon l'OS (peut être remplacé par piper)
    var outp = ""
    var exitCode = 0
    when defined(windows):
      let safeText = text.replace("'", "''")
      let cmd = "powershell -Command \"Add-Type -AssemblyName System.Speech; (New-Object System.Speech.Synthesis.SpeechSynthesizer).Speak('" & safeText & "')\""
      (outp, exitCode) = execCmdEx(cmd)
    elif defined(macosx):
      let p = startProcess("say", args = @[text], options = {poStdErrToStdOut, poUsePath})
      outp = p.outputStream.readAll()
      exitCode = p.waitForExit()
      p.close()
    else:
      # Sous Linux, espeak est un standard de base (bien que robotique).
      let p = startProcess("espeak", args = @[text], options = {poStdErrToStdOut, poUsePath})
      outp = p.outputStream.readAll()
      exitCode = p.waitForExit()
      p.close()

    if exitCode == 0:
      return "Audio successfully played."
    else:
      return "TTS Error (" & $exitCode & "): " & outp

proc speakTool*(): Tool =
  ## Stable public constructor for the built-in speak tool.
  result = speakMessageTool()
  result.name = "speak"
