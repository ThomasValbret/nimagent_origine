## Document Reader Tool
## Reads and converts documents (PDF, DOCX, MD, TXT) to Markdown via pandoc.

import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/[osproc, strutils, streams]

llmTool "Read and convert a document (PDF, DOCX, MD, TXT) to Markdown text using pandoc.":
  proc readAnyDocument*(path: string): Future[string] {.async.} =
    if path == "": return "Error: path is required."
    let p = startProcess("pandoc", args = @["-s", path, "-t", "commonmark"], options = {poStdErrToStdOut, poUsePath})
    let output = p.outputStream.readAll()
    let exitCode = p.waitForExit()
    p.close()
    if exitCode != 0: return "Pandoc error: " & output
    return output
