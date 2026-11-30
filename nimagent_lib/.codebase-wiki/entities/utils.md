---
id: utils
type: entity
last_updated: "2026-05-13"
---
# utils

> **Summary**: Couches de compatibilité async/json/http. Permettent le changement de backend sans modifier le reste du SDK.

## Location
- `src/utils/async_compat.nim` — Abstraction `Future[T]` (chronos vs asyncdispatch)
- `src/utils/json_compat.nim` — Helpers JSON (parse, pretty, sérialisation)
- `src/utils/http_compat.nim` — Abstraction HTTP client (std/httpclient vs chronos/httpclient)
- `src/utils/logs.nim` — Logging utilitaire

## Responsabilités
- **async_compat**: `Future[T]`, `async`, `await`, `sleepAsync` compatibles chronos/asyncdispatch
- **json_compat**: wrappers autour de `std/json` avec gestion d'erreur
- **http_compat**: `HttpClient`, `post`, `get`, `newHttpClient()` avec gestion SSL

## Design Decisions
- Le flag `-d:useChronos` bascule tout le SDK d'asyncdispatch vers chronos.
- Seuls les modules dans `utils/` sont sensibles à ce flag; le reste est agnostique.

## Évolution
- Les couches de compatibilité empêchent le SDK d'utiliser directement les APIs std optimisées. Une fois le backend chronos validé, on pourrait supprimer la compatibilité asyncdispatch.

---
*Last updated: 2026-05-13*
