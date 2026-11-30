---
id: compilation_guide
type: concept
last_updated: "2026-05-14"
---
# compilation_guide

> Guide de compilation du SDK nimagent — flags, backends, tailles binaires, cross-platform.

---

## Compilation rapide (développement)

```bash
nim c -r src/Eve.nim              # Compile + run l'exemple Eve
nim c src/nimagent.nim            # Compile la façade (bibliothèque)
nim c --path:src tests/test_tools.nim  # Compile un test
```

## Compilation release (production)

```bash
nim c -d:release -d:ssl src/Eve.nim
```

| Flag | Effet |
|------|-------|
| `-d:release` | Optimisations GCC, pas de stacktrace, plus rapide |
| `-d:ssl` | Active le support SSL pour HTTPS (requis pour les providers cloud) |
| `--threads:off` | Désactive le threading (requis pour le gateway à cause des globals trace) |
| `-d:useChronos` | Backend async chronos au lieu de asyncdispatch |
| `-d:useKyber` | Active la crypto post-quantique Kyber+AES-256 |

---

## Tailles binaires

| Build | Taille | Notes |
|-------|--------|-------|
| Debug | ~2.5 MB | Stacktraces, symboles, vérifications |
| Release | ~1.5 MB | Optimisé, stripé |
| Release + strip | ~1.2 MB | Sans symboles du tout |
| Gateway debug | ~2.0 MB | Serveur HTTP intégré |

---

## Backends async

### asyncdispatch (défaut)
```bash
nim c src/Eve.nim
```
- Standard library Nim
- Compatible avec `std/asyncnet`, `std/asynchttpserver`
- Limitation : `Future[T]` non composable avec d'autres runtimes

### chronos
```bash
nim c -d:useChronos src/Eve.nim
```
- Bibliothèque externe (Status.im)
- Performances supérieures, pas de memory leaks connus
- Incompatible avec `std/asynchttpserver` (nécessite adaptateur)
- Requis par certaines apps Status/Nimbus

---

## Crypto optionnelle

```bash
# Crypto PQ + AES-256 (nécessite nim_kyber + nimcrypto)
nim c -d:useKyber src/...
```

| Module | Sans -d:useKyber | Avec -d:useKyber |
|--------|------------------|------------------|
| `quantum_crypto.nim` | UNSAFE_STUB (rand) | Non utilisé |
| `kyber_crypto.nim` | Exclu (`when defined`) | Kyber-768 + AES-256-GCM réels |
| `cognitive_crypto.nim` | Exclu | Crypto adaptative V1-V5 |

---

## Cross-platform

| OS | Commande | Notes |
|----|----------|-------|
| Linux | `nim c src/Eve.nim` | ELF x86_64 |
| macOS | `nim c src/Eve.nim` | Mach-O x86_64/ARM64 |
| Windows | `nim c src/Eve.nim` | PE .exe |
| Linux ARM | `nim c --cpu:arm64 src/Eve.nim` | Cross-compile |

**Dépendances système** (computer_control) :
- Linux : `xdotool`, `scrot`, `tesseract`
- macOS : `cliclick` (alternative à xdotool)
- Windows : AutoIt (non implémenté)

---

## Vérification syntaxique

```bash
nim check src/nimagent.nim   # Vérification sans compilation
nim check src/Eve.nim
```

---

## Évolution
- ✅ Compilation stable sur tous les entry points
- 🟡 Gateway nécessite `--threads:off` (globals trace)

---
*Last updated: 2026-05-14*
