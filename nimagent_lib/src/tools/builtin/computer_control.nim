import ../../tools/registry
import ../../utils/async_compat
import ../../runtime/trace
import std/[osproc, os, strutils, random, json, streams]

proc getVisionTempDir*(): string =
  let envDir = getEnv("NIMAGENT_TMPDIR")
  if envDir != "":
    result = envDir
  else:
    result = getTempDir()
  if not dirExists(result):
    createDir(result)

proc requireBinary*(name: string): string =
  let path = findExe(name)
  if path == "":
    raise newException(OSError, "Binary '" & name & "' not found. Install it or check PATH.")
  return path

proc safeRun(cmd: string, args: openArray[string]): tuple[output: string, code: int] =
  ## Execute une commande sans passer par le shell (protection injection)
  let p = startProcess(cmd, args = @args, options = {poStdErrToStdOut, poUsePath})
  result.output = p.outputStream.readAll()
  result.code = p.waitForExit()
  p.close()

# Initialisation de la graine stochastique globale
randomize()

var stealthMode* = true ## Si activé, ajoute du bruit aléatoire (délais, trajectoires)

proc sleepHuman(minMs: int = 20, maxMs: int = 150) =
  ## Pause stochastique pour imiter un humain
  if stealthMode:
    sleep(rand(maxMs - minMs) + minMs)

proc humanMouseMove(endX, endY: int) =
  ## Déplace la souris avec une interpolation bruitée (faux Bézier) pour déjouer les pattern detectors
  discard requireBinary("xdotool")
  if not stealthMode:
    discard safeRun("xdotool", ["mousemove", $endX, $endY])
    return

  # Récupère la position actuelle
  let (outp, code) = safeRun("xdotool", ["getmouselocation"])
  var startX = endX
  var startY = endY
  if code == 0:
    let parts = outp.split(" ")
    if parts.len >= 2:
      try:
        startX = parseInt(parts[0].replace("x:", ""))
        startY = parseInt(parts[1].replace("y:", ""))
      except CatchableError as e:
        traceError("computer_control", "mouse_parse: " & e.msg)

  # Nombre de micro-étapes aléatoire
  let steps = rand(15..35)
  for i in 1..steps:
    let t = i.float / steps.float
    # Mouvement linéaire + Bruit aléatoire (tremblement humain)
    var currX = int(float(startX) + t * float(endX - startX))
    var currY = int(float(startY) + t * float(endY - startY))

    if i < steps:
      currX += rand(-4..4)
      currY += rand(-4..4)

    discard safeRun("xdotool", ["mousemove", $currX, $currY])
    sleepHuman(2, 12)

llmTool "Active ou désactive le mode furtif stochastique.":
  proc enable_stealth*(enabled: bool): string =
    stealthMode = enabled
    return "Mode furtif stochastique (Anti-Bot) défini sur : " & $enabled


llmTool "Clique à une position exacte (X, Y) sur l'écran avec une trajectoire humaine si stealth est activé.":
  proc mouse_click*(x: int, y: int, button: string = "left"): string =
    discard requireBinary("xdotool")
    humanMouseMove(x, y)
    sleepHuman(100, 400) # L'humain fait une micro-pause avant de cliquer

    let btnCode = if button == "right": "3" elif button ==
        "middle": "2" else: "1"
    let (outp, code) = safeRun("xdotool", ["click", btnCode])
    if code == 0:
      return "Cliqué avec succès aux coordonnées (" & $x & ", " & $y & ")."
    return "Erreur lors du clic: " & outp

llmTool "Tape du texte au clavier avec une vitesse variable stochastique.":
  proc keyboard_type*(text: string, enter: bool = false): string =
    discard requireBinary("xdotool")
    if not stealthMode:
      discard safeRun("xdotool", ["type", "--delay", "10", text])
      if enter:
        discard safeRun("xdotool", ["key", "Return"])
    else:
      for i, c in text:
        discard safeRun("xdotool", ["type", $c])
        if rand(1..10) == 1: sleepHuman(150, 300)
        else: sleepHuman(40, 110)
      if enter:
        sleepHuman(200, 600)
        discard safeRun("xdotool", ["key", "Return"])
    return "Texte tapé avec succès."

llmTool "Appuie sur une touche spéciale (ex: Return, Escape, Tab, ctrl+c, Page_Down).":
  proc keyboard_key*(key: string): string =
    discard requireBinary("xdotool")
    let (outp, code) = safeRun("xdotool", ["key", key])
    if code == 0:
      return "Touche pressée: " & key
    return "Erreur de frappe: " & outp

llmTool "Prend une capture de l'écran entier. Le fichier est sauvegardé.":
  proc take_screenshot*(savePath: string = getVisionTempDir() / "eve_vision.png"): string =
    discard requireBinary("scrot")
    let (outp, code) = safeRun("scrot", ["-z", "-o", savePath])
    if code == 0:
      return savePath
    return "Erreur de capture: scrot est-il installé ? (" & outp & ")"

llmTool "Fait défiler l'écran (scroll). direction: up ou down.":
  proc mouse_scroll*(direction: string = "down", amount: int = 3): string =
    discard requireBinary("xdotool")
    let btn = if direction == "up": "4" else: "5"
    var args: seq[string] = @[]
    for i in 1..amount:
      args.add("click")
      args.add(btn)
    let (outp, code) = safeRun("xdotool", args)
    if code == 0: return "Scroll " & direction & " effectué."
    return "Erreur scroll: " & outp

llmTool "Retourne les coordonnées actuelles (X, Y) de la souris.":
  proc get_mouse_position*(): string =
    discard requireBinary("xdotool")
    let (outp, code) = safeRun("xdotool", ["getmouselocation"])
    if code == 0: return outp.strip()
    return "Erreur position: " & outp

llmTool "Clique, maintient enfoncé, déplace la souris stochastiquement vers endX, endY et relâche.":
  proc mouse_drag*(startX: int, startY: int, endX: int, endY: int): string =
    humanMouseMove(startX, startY)
    sleepHuman(100, 300)

    discard safeRun("xdotool", ["mousedown", "1"])
    sleepHuman(50, 150)

    humanMouseMove(endX, endY)
    sleepHuman(100, 300)

    discard safeRun("xdotool", ["mouseup", "1"])
    return "Glisser-déposer de (" & $startX & "," & $startY & ") vers (" &
        $endX & "," & $endY & ")."

llmTool "Cherche une fenêtre par son nom (ex: Chrome, Firefox, Terminal) et la met au premier plan.":
  proc window_focus*(windowName: string): string =
    discard requireBinary("xdotool")
    let (outp, code) = safeRun("xdotool", ["search", "--name", windowName, "windowactivate"])
    if code == 0: return "Fenêtre " & windowName & " au premier plan."
    return "Impossible de trouver ou d'activer la fenêtre " & windowName & outp

llmTool "Macro-Action: Cherche un mot ou un texte spécifique sur l'écran (via OCR) et clique dessus.":
  proc click_text_on_screen*(textToFind: string): string =
    discard requireBinary("scrot")
    discard requireBinary("tesseract")
    let imgPath = getVisionTempDir() / "stealth_vision_click.png"
    discard safeRun("scrot", ["-z", "-o", imgPath])

    let tempOut = getTempDir() / "ocr_click"
    let (outp, exitCode) = safeRun("tesseract", [imgPath, tempOut, "tsv"])

    if exitCode != 0:
      return "Erreur OCR lors de la recherche du texte : " & outp

    let tsvFile = tempOut & ".tsv"
    if not fileExists(tsvFile):
      return "Erreur: Fichier TSV non généré par Tesseract."

    let content = readFile(tsvFile)
    removeFile(tsvFile)

    # Format TSV Tesseract (12 colonnes):
    # level page_num block_num par_num line_num word_num left top width height conf text

    let lines = content.splitLines()
    let searchLower = textToFind.toLowerAscii()

    var found = false
    var bestLeft, bestTop, bestWidth, bestHeight: int

    # On commence à 1 pour ignorer l'en-tête (level, page_num, ...)
    for i in 1..<lines.len:
      let parts = lines[i].split('\t')
      if parts.len >= 12:
        let word = parts[11].strip()
        if word.len > 0 and searchLower in word.toLowerAscii():
          try:
            bestLeft = parseInt(parts[6])
            bestTop = parseInt(parts[7])
            bestWidth = parseInt(parts[8])
            bestHeight = parseInt(parts[9])
            found = true
            break
          except:
            continue

    if found:
      let centerX = bestLeft + (bestWidth div 2)
      let centerY = bestTop + (bestHeight div 2)
      humanMouseMove(centerX, centerY)
      sleepHuman(100, 300)
      discard safeRun("xdotool", ["click", "1"])
      return "Texte '" & textToFind & "' trouvé et cliqué avec succès en (" & $centerX & ", " & $centerY & ")."
    else:
      return "Le texte '" & textToFind & "' n'a pas été trouvé sur l'écran."

llmTool "Extrait et retourne tout le texte visible à l'écran. Utile pour les modèles sans vision pour comprendre le contexte actuel.":
  proc scrape_screen_text*(): string =
    discard requireBinary("scrot")
    discard requireBinary("tesseract")
    let imgPath = getVisionTempDir() / "stealth_vision_scrape.png"
    discard safeRun("scrot", ["-z", "-o", imgPath])

    let tempOut = getTempDir() / "ocr_scrape"
    let (outp, exitCode) = safeRun("tesseract", [imgPath, tempOut])

    let txtFile = tempOut & ".txt"
    if fileExists(txtFile):
      result = readFile(txtFile).strip()
      removeFile(txtFile)
      if result == "": result = "Aucun texte détecté sur l'écran."
    else:
      result = "Erreur OCR lors du scraping : " & outp
