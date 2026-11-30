# Skill: Beta Coding Agent — Nim Language Pitfalls & Project Patterns

> **Usage:** Read this skill before reviewing or editing the `nimagent_lib` codebase.  
> **Scope:** Nim SDK for LLM agents (async, macro-heavy, multi-backend compat).

---

## 1. `ref object` vs `object` — Default to value types

**Observation:** This codebase uses `ref object` everywhere (`Agent`, `MemoryHistory`, `SkillManager`, etc.).

**Why it feels unnatural:** In Nim, `ref` means heap allocation + GC tracing. Value types (`object`) are zero-cost, stack-friendly, and work with `noGC` / ORC / ARC determinism. An SDK advertised as "compiled, fast" benefits from value semantics when ownership is clear.

**When `ref` is justified:**
- Shared mutable state between agents (swarm nodes)
- Recursive / cyclic data structures
- Large objects that must not be copied per call

**When `object` would suffice:**
- `Message` (small, POD, used in `seq`)
- `AgentConfig` (configuration snapshot)
- `ToolCall` (created and dropped frequently)

**Project pattern:** The author uses `ref` systematically. Treat this as a design choice to respect unless optimising for memory pressure.

---

## 2. `method` + Polymorphism — Know the dispatch cost

**Observation:** `LLMProvider` uses `method` for dynamic dispatch (`generate`, `getEmbedding`, `isAlive`, etc.).

**Why it feels unnatural:** Nim `method` relies on runtime type info and vtables. It is heavier than:
- `proc` fields inside an `object` (closure table, ~4× faster dispatch)
- `concept` / generics (zero-cost, compile-time)

**Trade-off in this project:** `method` is idiomatic for OOP-style plugin architectures, but the provider list is bounded (<10). A closure-table pattern would be just as clean and faster.

**What to do:** Leave `method` as-is; replacing it is a large refactor. If writing a new provider, use `method` to stay consistent.

---

## 3. `method` + `{.async.}` — Nim compiler quirk

**Observation:** `method` cannot directly carry `{.async.}` in some Nim versions. In this code, async methods seem to compile.

**Why it is tricky:** Nim's async macro expands the proc body before method dispatch. If you ever see "async and method don't mix" errors, switch to closure-object pattern (cf. §5).

---

## 4. Std Modules — `std/` prefix is mandatory for Nim ≥ 2.0

**Observation:** The project already uses `std/[json, os, ...]` consistently.  
**Good.** Keep it that way. Some examples on the internet omit `std/` and break on recent Nim.

---

## 5. Nim `export` behaviour — re-export chains

**Observation:** `nimagent.nim` imports and re-exports ~30 submodules with `export x`.

**Why it feels unnatural:** In Python, `from .x import *` explicitly names symbols. Nim's `export` is transitive (module-level). It is concise but hides the public surface from grep.

**Practical issue:** If two submodules export the same symbol name, the user of `import nimagent` sees the last one defined in the import order (silent shadowing).

**What to do:**  
When adding a new module to `nimagent.nim`, check that no name collision exists in already-exported modules.

---

## 6. `when defined(...)` branching — Compile-time backends

**Observation:** The project has three `when defined(...)` backends:
- `useChronos`  → async backend
- `useJsony`    → JSON serializer  
- (implicit)    → std defaults

**Why it feels unnatural:** In most languages, backend switching is done via dependency injection or traits. Nim's `when` is zero-cost but splits the codebase into mutually invisible halves. A statement valid in the `else` branch may not even parse in the `when defined(...)` branch.

**Critical trap:**  
Types defined inside `when defined(...)` blocks can diverge silently. Example from this project:

```nim
# http_compat.nim
when defined(useChronos):
  type HttpCompatResponse* = object
    code*: int          # ← int
else:
  type HttpCompatResponse* = object
    code*: HttpCode     # ← enum
    headers*: HttpHeaders
```

The user of `HttpCompatResponse` must write code that compiles for **both** branches simultaneously, or risk a green build on one backend and a red build on the other.

**Fix pattern (applied in this project):** Move type fields outside conditional blocks, or unify them. See `skillnimbeta.md` §10 for the applied fix.

---

## 7. JSON DOM manipulation — `jsony` is NOT a drop-in replacement for `std/json`

**Observation:** `json_compat.nim` tried to alias `JsonNode = string` when `useJsony` is defined.

**Why it is broken:** `jsony` is a serializer/deserializer. It maps Nim AST ↔ JSON text at compile time. It has no runtime DOM (no `JObject`, `JArray`, `[]`, `hasKey`, `getStr`, …). Aliasing `JsonNode = string` and overriding `parseJson` to return a raw string destroys every downstream consumer that does `node["key"]`.

**What to do:**  
Never replace `JsonNode` with a string alias. If you need both backends, keep `std/json.JsonNode` as the universal runtime type, and expose `jsony` only as optional helpers for typed serialization:

```nim
proc toJsony*[T](v: T): string = jsony.toJson(v)
proc fromJsony*[T](s: string, _: typedesc[T]): T = jsony.fromJson(s, T)
```

This preserves `JsonNode` everywhere while offering jsony speed for known schemas.

---

## 8. `std/httpcore.HttpCode` is an enum — interpolation gotcha

**Observation:** In the asyncdispatch branch, `response.code` is `HttpCode` (enum: `Http200`, `Http404`, …).

**Subtle behaviour:** `$Http200` yields the string `"200"`, so interpolation `fmt"HTTP {response.code}"` happens to work.  
But `int(Http200) == 200` must be explicit if you need numeric comparison (`response.code.int >= 500`).

**After unification (int):** Code becomes uniformly numeric. Interpolation still works via implicit `$` conversion. Numeric comparisons are direct.

---

## 9. `seq` appending — `add` vs `&=`

**Observation:** The codebase mixes `seq.add(x)` and `seq &= x`.

**Why it matters:** `&=` is sugar for `seq = seq & x`, which allocates a new seq + copies. `add(x)` grows in-place (amortised).  
For hot loops (message history, tool calls, embeddings), prefer `add`.

**Found in:** `memory/basic_memory.nim`, `agent.nim` (compaction loop).

---

## 10. Memory sliding-window algorithm — fragile index arithmetic

**Observation:** `basic_memory.nim` sliding window has a logic gap (see detailed analysis in session).

**Pattern:** When implementing sliding windows with orphan-prevention (Tool messages without their Assistant parent), use **slice-based deletion** rather than index-based deletion. Example rewrite pattern:

```nim
# Instead of:
while ...:
  delete(0)             # re-indexes everything
  delete(1)

# Prefer:
let cutoff = findOldestSafeIndex()
messages = messages[^cutoff .. ^1]   # O(1) slice + one allocation
```

---

## 11. Hook dispatch pattern — repeated `nil` checks

**Observation:** `RuntimeHooks` stores 6 optional callbacks, each checked with `if hook != nil` in the hot ReAct loop.

**Why it feels unnatural:** Six branches per cycle, when most hooks are unregistered, is pure overhead.

**Alternative pattern used elsewhere in Nim:** Store hooks in a `seq[EventHandler]` or dispatch table. Empty seq → zero branches. Registered hooks → 1–2 branches.

**What to do:** Refactor only if profiling shows hook checks as a hotspot. Otherwise, the current explicit pattern is readable.

---

## 12. Skill loading — File I/O in the inference hot path

**Observation:** `loadSkills()` walks the disk (`walkDir`, `readFile`) at every `agent.run()` call.

**Why it is problematic:** Disk I/O in a tight loop blocks the async event loop (even under `async`, file system calls on Linux are often synchronous). For 10 skills it's negligible; for 100+ or network drives, it's a latency spike.

**Fix pattern (applied):**
- Cache skills at agent creation.
- Expose `reloadSkills()` for explicit refresh.
- Optionally watch mtime if dynamic reload is needed.

---

## 13. Nim macros — `macro` AST introspection is powerful but brittle

**Observation:** `tools/registry.nim` defines `llmTool`, a macro that reads param types, defaults, and return types of a proc to auto-generate JSON Schema + closure wrapper.

**Why it feels unnatural:** Macro code is written against Nim's internal AST (`nnkProcDef`, `nnkIdent`, `nnkFormalParams`, …). The macro must handle:
- Positional vs keyword params
- Default values (`nnkEmpty` check)
- Generic return types (`Future[T]` detection)
- Async vs sync body generation

**When it breaks:**
- A new Nim AST node kind is introduced (rare but possible across major versions)
- The user writes a proc with `var` params or open arrays
- The proc uses a type alias that the macro resolves to a complex expression (`nnkBracketExpr` nesting)

**What to do:**  
Read the macro body carefully if you add a new tool type. Test with `macroexpand` / `dumpTree` when in doubt.

---

## 14. `agent.nim` ReAct loop — monolithic but clear

**Observation:** `run()` is ~120 lines covering: skill injection, memory append, compaction, tools loop, hooks, error handling, persistence.

**Why it feels both good and bad:**
- Good: the whole agent lifecycle is visible in one place.
- Bad: adding a new phase (e.g., pre-filter, RAG retrieval) requires patching inside the loop, increasing merge conflict risk.

**Pattern:** The monolith is acceptable for v0.x. If the loop grows past 200 lines, extract pipeline stages into `proc` with a shared context object.

---

## 15. `defer:` with async clients

**Observation:** Provider code uses `defer: client.close()` immediately after client creation.

**Nim gotcha:** `defer` runs at the end of the **current scope**, not after `await`. In async code:

```nim
let client = newHttpCompatClient()
defer: client.close()
let response = await client.post(...)   # client may close here? No, scope end is after await.
```

Actually in Nim, `defer` is safe across `await` because the scope is lexical. But under `exceptions:goto` (ARC/ORC), `defer` + async can produce subtle RAII ordering issues.

**Verdict:** The current pattern is fine, but `try/finally` is more explicit for reviewers:

```nim
let client = newHttpCompatClient()
try:
  let response = await client.post(...)
finally:
  client.close()
```

---

## 16. Compiling and testing

**How to verify a change:**
```bash
cd /home/quentin/Work/nim/nimagent_lib
nim c -r src/Eve.nim              # smoke test (default backend)
nim c -d:useChronos src/Eve.nim   # compile-check Chronos branch
```

**Note:** The project has no formal `tests/` directory yet. All verification is compile + run Eve.

---

## 17. `div` cannot be used as a loop variable name

**Hard error, not a warning.** Nim treats `div` as a built-in operator (integer division). Using it as a variable name in a `for` loop produces:
```
Error: identifier expected, but got 'keyword div'
```

**Affected code:**
```nim
for div in findAllTags(html, "div"):   # COMPILE ERROR
```

**Fix:** Rename the loop variable to anything else (`divNode`, `d`, etc.).

**Other built-in operators to avoid as variable names:** `mod`, `shl`, `shr`, `and`, `or`, `xor`, `not`, `in`, `notin`, `is`, `isnot`, `of`. Some are more permissive than others; `div` and `mod` are strictly reserved in identifier positions.

---

## 18. `StringTableRef` operators require `std/strtabs`

**Observation:** `xmltree.XmlNode.attrs` is typed as `XmlAttributes == StringTableRef`. Attempting to use `hasKey` or `[]` without importing `std/strtabs` yields a type mismatch:
```
Error: expression expected, but found ')'
# or
Error: type mismatch: hasKey(attrs(node), attr)
```

**Why it is confusing:** `strtabs` is part of the standard library but is **not** auto-imported by `xmltree` or `htmlparser`, even though `XmlAttributes` is a public alias for `StringTableRef`.

**Fix:** Always import `std/strtabs` when working with XML/HTML attribute tables.

---

## 19. `std/htmlparser` is deprecated in Nim ≥ 2.0

**Observation:** `import std/htmlparser` generates:
```
Warning: use `nimble install htmlparser` and import `pkg/htmlparser` instead; htmlparser is deprecated
```

**Status:** The module still compiles and works, but it may be removed in a future Nim version.

**Short-term fix** (avoids adding a nimble dependency):
```nim
{.push warning[Deprecated]: off.}
import std/htmlparser
{.pop.}
```

**Long-term fix:** Add `htmlparser` as a nimble dependency and use `import pkg/htmlparser`.

**Note:** `std/xmltree` is **not** deprecated and remains the canonical tree type.

---

## 20. `StringTableRef[]` returns `""` for missing keys

**Observation:** Unlike `TableRef` (which raises `KeyError`), `StringTableRef` defaults to `""` for absent keys. This means:
```nim
node.attrs["class"]   # returns "" if no class attribute
```

**Practical consequence:** You can simplify `getAttr` to:
```nim
proc getAttr(node: XmlNode, attr: string): string =
  if node.kind == xnElement and node.attrs != nil:
    return node.attrs[attr]   # safe, returns "" for missing
  return ""
```

No need for `hasKey`, `in`, or exception handling.

---

## 21. `StringTableRef[]` lève `KeyError` — ne retourne PAS `""`

**Erreur constatée :** `KeyError: key not found: class`

```nim
# AVANT (plantage)
node.attrs["class"]   # KeyError si l'attribut n'existe pas

# APRÈS (safe)
import std/strtabs
getOrDefault(node.attrs, "class", "")
```

**Leçon :** Même si `StringTableRef` fait partie de `strutils`, son opérateur `[]` lève une exception sur clé manquante. `getOrDefault` est le seul accès sûr.

---

## 22. Anti-bot : moins c'est mieux

**Observation :** Un client avec une dizaine de headers (`Sec-Fetch-*`, `DNT`, `Upgrade-Insecure-Requests`, `Cache-Control`) était bloqué par DuckDuckGo.

**Solution :** Réduire à 4 headers suffit pour passer :
```nim
newHttpCompatClient(@[
  ("User-Agent", pickUserAgent()),
  ("Accept", "text/html,application/xhtml+xml,..."),
  ("Accept-Language", "en-US,en;q=0.5"),
  ("Connection", "keep-alive")
])
```

**Bonus :** Retirer `Accept-Encoding: gzip` évite de recevoir du contenu binaire compressé que `AsyncHttpClient` ne décompresse pas toujours correctement.

---

## 23. `encodeUrl` remplace les espaces par `%20` ; DDG préfère `+`

```nim
let url = "https://html.duckduckgo.com/html/?q=" & encodeUrl(query).replace("%20", "+")
```

---

## 24. Scraping : rate-limiting réel, pas bug de parsing

**Symptôme :** `searchDuckDuckGo` retournait 0 résultats aléatoirement.
**Cause :** Pas un bug de parsing, mais une protection anti-bot de DDG.
**Fix :**
- Délai initial 1500–3000 ms (pas 300 ms).
- Retry 3× avec backoff exponentiel (`1500 + attempt*500` → `3000 + attempt*1000`).
- Requêtes consécutives rapides = blocage quasi-garanti.

---

## 25. `-d:ssl` obligatoire pour toute requête HTTPS

**Sinon :** `SSL support is not available. Cannot connect over SSL. Compile with -d:ssl to enable.`

```bash
nim c -d:ssl -r src/tools/builtin/web_search.nim   # correct
nim c    -r src/tools/builtin/web_search.nim         # échec SSL
```

**Note :** Le projet `nimagent_lib` compile correctement sans `-d:ssl` (Eve.nim), mais les outils réseau qui tapent en HTTPS nécessitent le flag.

---

## 26. `HttpCompatClient` est un wrapper, pas un `AsyncHttpClient` natif

**Erreur :** `undeclared field: 'timeout' for type http_compat.HttpCompatClient`

**Explication :** `HttpCompatClient` (mode asyncdispatch) est un `ref object` :
```nim
type
  HttpCompatClient = ref object
    client: AsyncHttpClient
    defaultHeaders: HttpHeaders
```

On ne peut pas accéder à `client.timeout` directement via l'alias. S'il faut un timeout, il faut l'implémenter en haut niveau (ex: `withTimeout` de `std/asyncfutures`) ou ignorer si les retries suffisent.

---

*Skill mis à jour après session de fignolage — 2026-05-11.*
