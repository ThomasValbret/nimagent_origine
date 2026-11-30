## NeuroA Standalone
## =================
## Exemple d'utilisation autonome du module NeuroA
## sans cycle ReAct ni agent complet.
##
## Usage :
##   nim c -p:../src neuroa_standalone.nim
##   ./neuroa_standalone

import ../nimagent
import std/[json, strutils]

proc main() =
  echo "=== NeuroA Standalone Demo ===\n"

  # Initialisation directe de la session NeuroA
  var session = newNeuroASession()
  echo "Session NeuroA initialisée."

  # ─── Exemple 1 : Décodeur littéral ───
  let text1 = """Cher collègue,
Compte tenu des recommandations du service, je souhaite que vous ayez la première semaine un seul dossier comme référent. Nous ferons le point en fin de semaine avant d'adapter votre charge. Je remercie d'avance du respect de ces consignes.
Bien à vous."""

  echo "\n--- Exemple 1 : Décodeur littéral ---"
  let decoded = session.decodeLiteral(text1)
  echo "Texte original :\n", text1, "\n"
  echo "Décodeur littéral :\n", decoded.toJson().pretty

  # ─── Exemple 2 : Évaluation des hypothèses ───
  let text2 = "Mon manager m'a dit que ma contribution était 'intéressante' mais qu'il fallait 'voir plus large'."

  echo "\n--- Exemple 2 : Évaluation des hypothèses ---"
  let cert = session.evaluateHypotheses(text2)
  echo "Texte : ", text2, "\n"
  echo "Hypothèses évaluées :\n", cert.toJson().pretty

  # ─── Exemple 3 : Lecteur de réception ───
  let text3 = "Je suis désolé si mon message a été mal interprété, je ne voulais absolument pas vous froisser."

  echo "\n--- Exemple 3 : Lecteur de réception ---"
  let read = session.readReception(text3)
  echo "Mon texte : ", text3, "\n"
  echo "Lecture de réception :\n", read.toJson().pretty

  # ─── Exemple 4 : Synthèse d'options ───
  let context = "Je dois répondre à un email où mon manager sous-entend que ma performance est insuffisante sans le dire explicitement."

  echo "\n--- Exemple 4 : Synthèse d'options ---"
  let opts = session.getOptions(context)
  echo "Contexte : ", context, "\n"
  echo "Options suggérées :\n", opts.toJson().pretty

  # ─── Exemple 5 : Pipeline complet ───
  echo "\n--- Exemple 5 : Pipeline complet ---"
  let receivedText = "Il serait préférable que vous vous conformiez aux procédures établies avant de prendre des initiatives."
  let ownText = "J'ai pensé que ma méthode était plus efficace."
  let userIntent = "Défendre mon approche sans créer de conflit."

  let pipelineResult = session.fullPipeline(receivedText, ownText, userIntent)
  echo "Texte reçu : ", receivedText, "\n"
  echo "Mon texte : ", ownText, "\n"
  echo "Pipeline complet :\n", pipelineResult.pretty

  # ─── Exemple 6 : Analyse contextuelle avec skills ───
  echo "\n--- Exemple 6 : Analyse contextuelle (tech) ---"
  let techText = "Le lead a dit que ma PR était 'pas mal pour un débutant' et qu'il allait 'la refactoriser lui-même'."
  let analysis = session.analyzeWithContext(techText, contextName = "tech", maxRisk = 2)
  echo "Texte : ", techText, "\n"
  echo "Analyse contextuelle (tech) :\n", analysis.toJson().pretty

  # ─── Exemple 7 : Liste des contextes disponibles ───
  echo "\n--- Exemple 7 : Contextes disponibles ---"
  let contexts = session.listAvailableContexts()
  echo "Contextes chargés : ", contexts.join(", ")

  # ─── Exemple 8 : Options par contexte ───
  if contexts.len > 0:
    echo "\n--- Exemple 8 : Options pour le premier contexte ---"
    let firstCtx = contexts[0]
    let skillOpts = session.suggestOptionsForContext(firstCtx, maxRisk = 2)
    echo "Contexte : ", firstCtx, "\n"
    var optsArr = newJArray()
    for o in skillOpts:
      optsArr.add(%*{"id": o.id, "label": o.label, "action": o.action, "risk": o.risk})
    echo "Options :\n", optsArr.pretty

  echo "\n=== Fin de la démo NeuroA ==="

when isMainModule:
  main()
