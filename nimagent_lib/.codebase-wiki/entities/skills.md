---
id: skills
type: entity
last_added: "2026-05-14"
---
# skills

> **Summary**: Gestionnaire de skills extensibles — chargement depuis répertoire, injection dans le contexte agent.

## Location
`src/skills/skill_manager.nim`

## Responsabilités
- `newSkillManager(skillDir: string)` — instancie un gestionnaire pointant vers un dossier `.md`
- `loadSkills()` — scanne le répertoire, parse les fichiers Markdown, stocke dans un cache interne
- `getSkillPrompt()` — retourne la concaténation des prompts de skills activés pour injection dans `agent.run()`
- `enableSkill(name)` / `disableSkill(name)` — activation/désactivation par nom

## Dépendances
- `std/[os, strutils, json]`

## Dépendants
- `agent.nim` (injection dans le cycle ReAct, étape 1)

## Design Decisions
- Les skills sont des fichiers Markdown simples avec un frontmatter YAML (nom, description, activé)
- Chargé au boot de l'agent via `sk.loadSkills()` pour éviter le I/O dans la hot loop
- `newAgent()` crée automatiquement un manager vide si non fourni

## Évolution
- 🟡 Alpha. Fonctionnel mais mérite un système de versioning et de dépendances inter-skills.

---
*Last updated: 2026-05-14*
