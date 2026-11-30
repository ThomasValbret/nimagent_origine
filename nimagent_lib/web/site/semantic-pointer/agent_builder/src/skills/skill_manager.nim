
import std/[os, strutils]

type
  Skill* = object
    name*: string
    content*: string
    category*: string

  SkillManager* = ref object
    skills*: seq[Skill]
    skillDir*: string
    loaded*: bool

proc newSkillManager*(skillDir: string = "skills"): SkillManager =
  SkillManager(skills: @[], skillDir: skillDir, loaded: false)

proc loadSkills*(sm: SkillManager) =
  ## Charge tous les fichiers .md du répertoire de compétences.
  ## Si déjà chargé, ne fait rien (utiliser reloadSkills() pour forcer).
  if sm.loaded: return
  sm.skills = @[]
  if not dirExists(sm.skillDir): return
  for kind, path in walkDir(sm.skillDir):
    if kind == pcFile and path.endsWith(".md"):
      let name = extractFilename(path).changeFileExt("")
      sm.skills.add(Skill(
        name: name,
        content: readFile(path),
        category: "general"
      ))
  sm.loaded = true

proc reloadSkills*(sm: SkillManager) =
  ## Force le rechargement des compétences depuis le disque.
  sm.loaded = false
  sm.loadSkills()

proc getSkillPrompt*(sm: SkillManager): string =
  ## Génère le bloc de prompt à injecter avec toutes les compétences
  if sm.skills.len == 0: return ""
  result = "\n--- COMPÉTENCES ACTIVES ---\n"
  for skill in sm.skills:
    result &= "\n### " & skill.name & "\n" & skill.content & "\n"
  result &= "--- FIN COMPÉTENCES ---\n"

proc getSkill*(sm: SkillManager, name: string): string =
  ## Récupère une compétence par nom
  for skill in sm.skills:
    if skill.name == name: return skill.content
  return ""
