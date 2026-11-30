---
id: runtime
type: entity
last_updated: "2026-05-13"
---
# runtime

> **Summary**: Gestion d'erreurs unifiée, tracing multi-cible, hooks runtime de base.

## Location
- `src/runtime/errors.nim` — `AppError`, `ErrorKind`, `wrapException`
- `src/runtime/trace.nim` — `traceInfo`, `traceAction`, `traceError`, `traceAgent`
- `src/runtime/hooks.nim` — Définitions des hook types (`RuntimeHooks` est aussi dans `agent.nim`)

## Responsabilités
- `AppError`: encapsulation des exceptions `std` sans perte de contexte. Types d'erreur : IO, network, parse, validation, LLM, tool, config, embedding, search, memory
- `trace.nim`: logging vers console et fichier avec catégorisation (Info, Action, Error, Agent)
- `hooks.nim`: types de fonctions hook utilisées par `Agent` (beforeInference, afterInference, beforeToolCall, afterToolCall, onError, onCycleEnd)

## Dépendances
- `std/json`, `std/asyncdispatch`, `std/times`, `std/strutils`

## Dépendants
- Tous les modules : chaque module lève des `AppError` via `wrapException`
- `agent.nim` définit `RuntimeHooks` (ref object avec 6 callbacks async)

## Design Decisions
- `wrapException` permet de conserver le stack trace original tout en catégorisant l'erreur.
- Tracing écrit vers `stdout` + fichier optionnel. Pas de structuré (JSON) ni de niveaux de log configurables (debug/info/warn/error).

## Évolution
- Tracing mérite un système de niveaux de log et une sortie JSON structurée pour ingestion externe.

---
*Last updated: 2026-05-13*
