import ../../tools/registry
import ../../utils/async_compat
import std/[os, osproc, strutils, json]

llmTool "Exécute la reconnaissance optique de caractères (OCR) sur une image locale. Retourne le texte exact détecté.":
  proc run_ocr*(imagePath: string): string =
    if not fileExists(imagePath):
      return "Erreur: Le fichier image n'existe pas (" & imagePath & ")."

    let tempOut = getTempDir() / "ocr_output"
    let cmd = "tesseract " & quoteShell(imagePath) & " " & quoteShell(tempOut)
    let (outp, exitCode) = execCmdEx(cmd)

    if exitCode != 0:
      return "Erreur OCR (tesseract n'est peut-être pas installé): " & outp

    let txtFile = tempOut & ".txt"
    if fileExists(txtFile):
      result = readFile(txtFile).strip()
      removeFile(txtFile)
    else:
      result = "Erreur: Fichier résultat OCR non généré."

proc ocrTool*(): Tool =
  ## Stable public constructor for the OCR tool.
  result = run_ocrTool()
  result.name = "ocr"
