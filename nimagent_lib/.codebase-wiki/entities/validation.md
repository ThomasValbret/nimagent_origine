---
id: validation
type: entity
last_added: "2026-05-14"
---
# validation

> **Summary**: Validation JSON Schema pour arguments d'outils LLM. Sous-ensemble suffisant pour `tools/registry.nim`.

## Location
`src/validation/json_schema.nim`

## Responsabilités
- `validateJsonNode(node, schema)` — valide un `JsonNode` contre un schéma JSON Schema minimal
- Gère `type: "object"`, `"number"`, `"integer"`, `"string"`, `"boolean"`, `"array"`
- Gère `required`, `properties`, `minLength`, `maxLength`, `minimum`, `maximum`, `enum`
- Le retour est un `seq[string]` de messages d'erreur — vide = validation OK

## Dépendances
- `std/json`

## Dépendants
- `tools/registry.nim` (validation optionnelle des arguments avant exécution de l'outil)

## Évolution
- 🟡 Alpha. Subset minimal. Pas de support pour `oneOf`, `anyOf`, `allOf`, `pattern`, `$ref`.

---
*Last updated: 2026-05-14*
