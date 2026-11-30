## Browser Automation Tools (Linux/X11)
## Controls browser via xdotool shortcuts.

import ../../utils/async_compat
import ../../utils/json_compat
import ../registry
import std/[osproc, os, strutils, streams]

proc safeRun(cmd: string, args: openArray[string]): tuple[output: string, code: int] =
  ## Execute une commande sans passer par le shell (protection injection)
  let p = startProcess(cmd, args = @args, options = {poStdErrToStdOut, poUsePath})
  result.output = p.outputStream.readAll()
  result.code = p.waitForExit()
  p.close()

llmTool "Opens the web browser (firefox, google-chrome) on a specific URL. It will open in the foreground." :
  proc open_browser*(url: string, browserName: string = "firefox"): Future[string] {.async.} =
    let allowedBrowsers = ["firefox", "google-chrome", "chromium", "brave", "opera"]
    if browserName notin allowedBrowsers:
      return "Browser not allowed: " & browserName
    let p = startProcess(browserName, args = @[url], options = {poUsePath})
    p.close()
    sleep(2000)
    return "Navigateur (" & browserName & ") ouvert sur : " & url

llmTool "Navigates to a new URL in the ALREADY OPEN browser. Uses OS shortcuts: Ctrl+L (address bar) -> Type URL -> Enter." :
  proc browser_go_to*(url: string): Future[string] {.async.} =
    let cleanUrl = url.replace("'", "%27")
    discard safeRun("xdotool", ["key", "ctrl+l"])
    sleep(500)
    discard safeRun("xdotool", ["type", "--delay", "20", cleanUrl])
    sleep(500)
    discard safeRun("xdotool", ["key", "Return"])
    return "Navigation vers : " & url

llmTool "Changes browser zoom to better see elements. level can be: 'in' (Zoom +), 'out' (Zoom -), or 'reset' (Zoom 100%)." :
  proc browser_zoom*(level: string = "reset"): Future[string] {.async.} =
    let keys = case level:
      of "in": "ctrl+plus"
      of "out": "ctrl+minus"
      of "reset": "ctrl+0"
      else: "ctrl+0"
    discard safeRun("xdotool", ["key", keys])
    return "Zoom du navigateur réglé sur : " & level

proc browserAutomationTools*(): seq[Tool] =
  ## Returns all browser automation tools as a sequence for manual registration.
  return @[open_browserTool(), browser_go_toTool(), browser_zoomTool()]
