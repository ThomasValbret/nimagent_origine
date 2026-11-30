# SCHEMA.md

## Structure du wiki nimagent

### Types de page
| Type | Répertoire | Description |
|------|------------|-------------|
| entity | `entities/` | Modules, services, composants du SDK |
| concept | `concepts/` | Patterns architecturaux (ReAct, M6, SPA) |
| decision | `decisions/` | Décisions d'architecture et ADRs |

### Format YAML frontmatter
```yaml
---
id: <nom_module>
type: entity|concept|decision
last_updated: "YYYY-MM-DD"
---
```

### Liens internes
Utiliser `[[page_id]]` pour lier les pages entre elles.

*Schéma du wiki nimagent.*
