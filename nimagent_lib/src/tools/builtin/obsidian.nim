## Obsidian Tool
## Saves Markdown notes to a local obsidian vault directory.

import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/[os, strutils]

llmTool "Save a Markdown note to the local obsidian vault directory.":
  proc obsidianSaveNote*(title: string, content: string): Future[string] {.async.} =
    if content == "": return "Error: content is empty."
    let notePath = "obsidian" / (title & ".md")
    createDir("obsidian")
    writeFile(notePath, content)
    return "Note saved: " & notePath
