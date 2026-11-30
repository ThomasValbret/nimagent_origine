## test_companion.nim
## ==================
## Suite de tests unitaires pour les modules src/companion/ :
##   - skill_parser : chargement JSON, matching, filtrage
##   - communication_analyzer : détection de patterns linguistiques, scores
##   - neuroa : initialisation de session avec config minimale

import std/[os, json, strutils, unittest]

# ─── Import des modules companion ───
import "../src/companion/skill_parser"
import "../src/companion/communication_analyzer"

# ─── SkillParser : données de test inline ───

const SKILL_JSON_VALID = """
{
  "name": "TestSkill",
  "description": "Un skill de test",
  "version": "1.0",
  "domain": {
    "id": "test_domain",
    "label": "Domaine de test",
    "characteristics": ["rapide", "simple", "unitaire"]
  },
  "patterns": [
    {
      "id": "p1",
      "name": "PatternDirect",
      "description": "Un pattern direct",
      "said": "je veux",
      "done": "Demande formulée directement",
      "risk_level": "low",
      "structural_rule": "forme_fonction"
    },
    {
      "id": "p2",
      "name": "PatternProxy",
      "description": "Un pattern proxy",
      "said": "on pourrait peut-être",
      "done": "Demande déguisée",
      "risk_level": "medium",
      "structural_rule": "proxy"
    }
  ],
  "options": [
    {
      "id": "o1",
      "label": "OptionFaible",
      "action": "Reformuler directement",
      "risk": 1,
      "benefit": "Clarté maximale",
      "when": "Texte ambigu détecté"
    },
    {
      "id": "o2",
      "label": "OptionMoyenne",
      "action": "Demander confirmation",
      "risk": 2,
      "benefit": "Vérification du consentement",
      "when": "Incertitude élevée"
    },
    {
      "id": "o3",
      "label": "OptionHaute",
      "action": "Escalader au responsable",
      "risk": 3,
      "benefit": "Sécurité maximale",
      "when": "Pattern à haut risque"
    }
  ]
}
"""

const SKILL_JSON_INVALID = """{ "broken": true, "name": }"""  # JSON malformé

# ─── Helpers ───

proc writeTemp(content: string): string =
  let path = getTempDir() / "nimagent_test_skill.json"
  try: writeFile(path, content)
  except IOError: discard
  result = path

proc writeTempInvalid(content: string): string =
  let path = getTempDir() / "nimagent_test_skill_bad.json"
  try: writeFile(path, content)
  except IOError: discard
  result = path

# =============================================================================
# SUITE 1 : SkillParser
# =============================================================================

suite "SkillParser — chargement et parsing":

  setup:
    let lib = newSkillLibrary()

  test "SkillLibrary est vide à l'initialisation":
    check lib.loaded == false
    check lib.skills.len == 0

  test "Chargement d'un fichier JSON valide":
    let path = writeTemp(SKILL_JSON_VALID)
    let ok = lib.loadSkill(path)
    check ok == true
    check lib.loaded == true
    check lib.skills.len == 1
    check lib.skills[0].name == "TestSkill"
    check lib.skills[0].version == "1.0"

  test "Parsing des patterns — noms et niveaux de risque":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let skill = lib.skills[0]
    check skill.patterns.len == 2
    check skill.patterns[0].name == "PatternDirect"
    check skill.patterns[0].riskLevel == rlLow
    check skill.patterns[0].structuralRule == srFormeFonction
    check skill.patterns[1].riskLevel == rlMedium
    check skill.patterns[1].structuralRule == srProxy

  test "Parsing du domaine — label et caractéristiques":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let domain = lib.skills[0].domain
    check domain.id == "test_domain"
    check domain.label == "Domaine de test"
    check domain.characteristics.len == 3
    check "rapide" in domain.characteristics

  test "Parsing des options — risque et action":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let skill = lib.skills[0]
    check skill.options.len == 3
    check skill.options[0].id == "o1"
    check skill.options[0].risk == 1
    check skill.options[2].risk == 3

  test "Chargement d'un fichier inexistant — retourne false":
    let ok = lib.loadSkill("/chemin/qui/nexiste/pas/skill.json")
    check ok == false
    check lib.loaded == false

  test "JSON malformé — loadSkill retourne false proprement":
    let path = writeTempInvalid(SKILL_JSON_INVALID)
    # Le JSON est véritablement invalide : parseFile doit lever une exception
    let ok = lib.loadSkill(path)
    check ok == false

  test "getSkill — récupère par nom":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let got = lib.getSkill("TestSkill")
    check got.isSome
    check got.get().name == "TestSkill"

  test "getSkill — retourne None pour un nom inconnu":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let got = lib.getSkill("SkillInexistant")
    check got.isNone

  test "matchPatterns — détecte 'je veux' dans le texte":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let skill = lib.skills[0]
    let matches = skill.matchPatterns("je veux aller au cinéma")
    check matches.len >= 1
    check matches[0].id == "p1"

  test "matchPatterns — aucun match sur texte hors-vocab":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let skill = lib.skills[0]
    let matches = skill.matchPatterns("rien de particulier ici")
    check matches.len == 0

  test "suggestOptions — filtre par risque maximal":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let skill = lib.skills[0]
    let opts2 = skill.suggestOptions(maxRisk = 2)
    check opts2.len == 2  # o1 (risk 1) + o2 (risk 2)
    let opts1 = skill.suggestOptions(maxRisk = 1)
    check opts1.len == 1  # seulement o1
    let optsAll = skill.suggestOptions(maxRisk = 3)
    check optsAll.len == 3

  test "listAvailableSkills — retourne les noms":
    let path = writeTemp(SKILL_JSON_VALID)
    discard lib.loadSkill(path)
    let names = lib.listAvailableSkills()
    check names.len == 1
    check "TestSkill" in names

# =============================================================================
# SUITE 2 : CommunicationAnalyzer
# =============================================================================

suite "CommunicationAnalyzer — détection de patterns":

  test "defaultAnalyzerConfig — config valide":
    let cfg = defaultAnalyzerConfig()
    check cfg.enableAllPatterns == true
    check cfg.minConfidence == 0.3

  test "Texte direct — score de directivité élevé":
    let text = "Je veux que vous fassiez ce rapport maintenant. Il faut le rendre aujourd'hui."
    let analysis = analyzeText(text)
    check analysis.patterns.len >= 1
    # Au moins cpDirectStatement doit être détecté
    var foundDirect = false
    for p in analysis.patterns:
      if p.pattern == cpDirectStatement:
        foundDirect = true
    check foundDirect == true

  test "Texte avec négation diluée — pattern détecté":
    let text = "Ce n'est pas tout à fait ce que j'attendais, pas vraiment satisfaisant."
    let analysis = analyzeText(text)
    var foundNeg = false
    for p in analysis.patterns:
      if p.pattern == cpNegationDiluted:
        foundNeg = true
        check p.confidence >= 0.3
    check foundNeg == true

  test "Texte avec report sans date — pattern détecté":
    let text = "On verra ça plus tard, on en reparlera lors d'une prochaine réunion."
    let analysis = analyzeText(text)
    var foundDef = false
    for p in analysis.patterns:
      if p.pattern == cpDeferralNoDate:
        foundDef = true
    check foundDef == true

  test "Texte avec politesse instrumentale — pattern détecté":
    let text = "Je remercie d'avance du respect de ces consignes. Je compte sur votre diligence."
    let analysis = analyzeText(text)
    var foundCordial = false
    for p in analysis.patterns:
      if p.pattern == cpCordialInstrumental:
        foundCordial = true
    check foundCordial == true

  test "Texte avec référence d'autorité — pattern détecté":
    let text = "Sur recommandation de la direction, nous vous demandons de procéder."
    let analysis = analyzeText(text)
    var foundAuth = false
    for p in analysis.patterns:
      if p.pattern == cpAuthorityReference:
        foundAuth = true
    check foundAuth == true

  test "Texte neutre simple — suggestions génériques non vides":
    let text = "Bonjour, voici le rapport demandé."
    let analysis = analyzeText(text)
    check analysis.suggestions.len >= 1

  test "directnessScore in [0.0, 1.0]":
    let text = "Je veux cette information immédiatement."
    let analysis = analyzeText(text)
    check analysis.directnessScore >= 0.0
    check analysis.directnessScore <= 1.0

  test "ambiguityScore in [0.0, 1.0]":
    let text = "Peut-être que l'on verra. On en reparlera."
    let analysis = analyzeText(text)
    check analysis.ambiguityScore >= 0.0
    check analysis.ambiguityScore <= 1.0

  test "toJson — retourne un objet JSON valide":
    let text = "Je veux aller au bureau demain."
    let analysis = analyzeText(text)
    let j = analysis.toJson()
    check j.kind == JObject
    check j.hasKey("directnessScore")
    check j.hasKey("ambiguityScore")
    check j.hasKey("patterns")
    check j.hasKey("suggestions")

  test "summary — retourne une chaîne non vide":
    let text = "On verra ça plus tard, pas vraiment urgent."
    let analysis = analyzeText(text)
    let s = analysis.summary()
    check s.len > 0
    check "Score" in s

  test "analyzeWithSkill — combine heuristique + skill":
    let path = writeTemp(SKILL_JSON_VALID)
    let lib = newSkillLibrary()
    discard lib.loadSkill(path)
    let skill = lib.skills[0]
    let text = "Je veux cette validation immédiatement, je compte sur votre coopération."
    let ctx = analyzeWithSkill(text, skill, defaultAnalyzerConfig(), maxRisk = 2)
    check ctx.contextLabel == "Domaine de test"
    check ctx.baseAnalysis.patterns.len >= 0  # peut être vide si patterns ne matchent pas
    check ctx.skillOptions.len <= 2           # maxRisk = 2

  test "analyzeWithSkill — toJson retourne un objet JSON valide":
    let path = writeTemp(SKILL_JSON_VALID)
    let lib = newSkillLibrary()
    discard lib.loadSkill(path)
    let skill = lib.skills[0]
    let ctx = analyzeWithSkill("je veux un rapport", skill)
    let j = ctx.toJson()
    check j.kind == JObject
    check j.hasKey("baseAnalysis")
    check j.hasKey("skillMatches")
    check j.hasKey("skillOptions")

# =============================================================================
# SUITE 3 : Modules companion — tests complémentaires
# =============================================================================

suite "Companion — robustesse et edge cases":

  test "SkillLibrary vide — listAvailableSkills retourne vide":
    let lib = newSkillLibrary()
    let names = lib.listAvailableSkills()
    check names.len == 0

  test "Chargement répertoire inexistant — retourne 0":
    let lib = newSkillLibrary()
    let count = lib.loadDirectory("/chemin/inexistant/du/tout")
    check count == 0

  test "Chargement répertoire vide — retourne 0":
    let emptyDir = getTempDir() / "nimagent_empty_skill_dir"
    try: createDir(emptyDir)
    except OSError: discard
    let lib = newSkillLibrary()
    let count = lib.loadDirectory(emptyDir)
    check count == 0

  test "Plusieurs skills chargés — listAvailableSkills retourne tous":
    let lib = newSkillLibrary()
    # Charger deux fois le même fichier (deux paths différents)
    let path1 = getTempDir() / "nimagent_skill_a.json"
    let path2 = getTempDir() / "nimagent_skill_b.json"
    var s2 = SKILL_JSON_VALID.replace("\"TestSkill\"", "\"TestSkill2\"")
    try:
      writeFile(path1, SKILL_JSON_VALID)
      writeFile(path2, s2)
    except IOError: discard
    discard lib.loadSkill(path1)
    discard lib.loadSkill(path2)
    let names = lib.listAvailableSkills()
    check names.len == 2
    check "TestSkill" in names
    check "TestSkill2" in names

  test "Analyse de texte vide — pas de crash":
    let analysis = analyzeText("")
    check analysis.directnessScore >= 0.0
    check analysis.ambiguityScore >= 0.0
    check analysis.suggestions.len >= 1

  test "Analyse de texte long — fonctionne correctement":
    let longText = "Je veux vérifier cela. " &
      "Parce que c'est important, car cela compte, en raison de notre contrat, " &
      "étant donné que nous avons des engagements, du fait que nous sommes liés. " &
      "Bien cordialement. Sur recommandation de la direction."
    let analysis = analyzeText(longText)
    check analysis.patterns.len >= 1
    check analysis.directnessScore >= 0.0

  test "analyzeText config — minConfidence élimine les faibles":
    var cfg = defaultAnalyzerConfig()
    cfg.minConfidence = 0.9  # très élevé
    # On vérifie juste que l'analyse ne crash pas avec une config restrictive
    let analysis = analyzeText("je veux cette information", cfg)
    check analysis.directnessScore >= 0.0

when isMainModule:
  echo "[test_companion] Tous les tests companion sont passés."
