---
id: security
type: entity
last_updated: "2026-05-14"
---
# security

> **Summary**: Validation technique des actions, niveaux de sécurité (secNone/secStandard/secCognitif/secAlways), et couche cryptographique (placeholder API PQC + Kyber+AES-256 optionnel).

## Location
- `src/core/security.nim` — `SecurityLevel`, `GenericValidator`, validation technique Phase 1
- `src/security/quantum_crypto.nim` — Placeholder API PQC (⚠️ UNSAFE_STUB)
- `src/harness/kyber_crypto.nim` — Kyber KEM + AES-256-GCM (réel si `-d:useKyber`)

---

## Pourquoi blacklist + canonisation ? (Théorie)

La validation sécurité est un **tradeoff** :
- **Whitelist** (autoriser uniquement ce qui est safe) : plus sûr mais restrictive. Chaque nouvel outil doit être explicitement approuvé.
- **Blacklist** (interdire ce qui est dangereux) : plus permissif mais contournable. `cl1ck` au lieu de `click` passe.

**Solution nimagent** : blacklist renforcée + canonisation de chemins.
- `isDangerousAction` utilise **préfixe/suffixe/exact** (pas de substring naïf)
- `validateParameters` utilise `normalizedPath` pour résoudre les `..` réellement
- Détection double-encodage URL (`%252e%252e`)

Ce n'est pas une sandbox (l'agent a les droits du processus), mais c'est une première ligne de défense.

---

## SecurityLevel — 4 niveaux

```
┌─────────────┬─────────────────────────────────────────────┐
│   secNone   │ Aucune validation. Réservé aux sandbox.     │
├─────────────┼─────────────────────────────────────────────┤
│ secStandard │ Validation technique + HITL sur outils OS   │
├─────────────┼─────────────────────────────────────────────┤
│ secCognitif │ Réflexion LLM avant action + HITL         │
├─────────────┼─────────────────────────────────────────────┤
│  secAlways  │ HITL sur TOUTES les actions                 │
└─────────────┴─────────────────────────────────────────────┘
```

**HITL** = Human In The Loop (`stdin.readLine()`).

### Exemple : flow decision
```
Action proposée
    │
    ├── secNone ────────────────────► Exécute immédiatement
    │
    ├── secStandard ────────────────► validateParameters()
    │       │
    │       └── isDangerous? ──► HITL (y/N)
    │
    ├── secCognitif ────────────────► runCognitifCheck()
    │       │
    │       └── Réflexion LLM ──► HITL si doute
    │
    └── secAlways ──────────────────► HITL systématique
```

---

## validateParameters — Détection technique

### Path Traversal
```nim
let gv = initGenericValidator()
gv.validateParameters(%*{"path": "/etc/../etc/passwd"})
# → isValid: false, reason: "Path traversal detecté"

# Canonisation :
# /etc/../etc/passwd → normalizedPath → /etc/passwd
# startsWith("/etc") → true → bloqué
```

### Injection de commandes
```nim
gv.validateParameters(%*{"cmd": "ls; rm -rf /"})
# → isValid: false, reason: "Injection détectée: command separator"
```

### Encodage double URL
```nim
gv.validateParameters(%*{"path": "%252e%252e%252fetc%252fpasswd"})
# → isValid: false, reason: "Path traversal detecté"
```

---

## isDangerousAction — Matching renforcé

**Avant** (naïf) : `name.contains("write")` → faux positif sur `safe_write_file`

**Après** (Phase 1) : exact + prefix + suffix
```nim
const exactMatches = ["mouse_click", "exec", "bash", "shell", "sudo"]
# prefix: startsWith("write_"), startsWith("exec_")
# suffix: endsWith("_click"), endsWith("_exec")
```

`safe_write_file` → **passe** (pas dans exact, ne finit pas par `_write`)
`mouse_click` → **bloqué** (exact match)
`write_config` → **bloqué** (startsWith `write_`)

---

## HITL — Human In The Loop

```nim
echo "⚠️  [HITL] Autoriser l'action : mouse_click ({\"x\": 100, \"y\": 200})"
stdout.write "Confirmer ? (y/N) : "
stdout.flushFile()
if stdin.readLine().toLowerAscii() != "y":
  return false  # Action bloquée
```

---

## profileComputerVision — Risque

Ce profil :
- Désactive le harnais (pour économiser le contexte)
- Active `forceJson = true` (pas d'explication textuelle)
- Enregistre des outils OS (`mouse_click`, `keyboard_type`, `execCmdEx`)

**Risque** : avec `secNone`, l'agent peut exécuter des actions OS sans supervision. **Toujours** utiliser `secStandard` minimum avec ce profil.

---

## Modèle de sécurité dual

| Contexte | Modèle actif | Validation |
|----------|--------------|------------|
| SDK standalone | `core/security.nim` | GenericValidator + HITL |
| Harnais intégré | `harness/integration.nim` | Règles strictes + réflexion cognitive + HITL |

Le harnais force `secNone` pour observer les événements bruts (alimentation M4/M6). Un nouveau modèle de sécurité standard intégré au harnais est en réflexion.

---

## Évolution
- ✅ Phase 1 : canonisation, prefix/suffix matching, double encodage (2026-05-14)
- ✅ UNSAFE_STUB header sur quantum_crypto.nim (2026-05-14)
- 🟡 Pas de sandbox/chroot — l'agent a les droits du processus

---
*Last updated: 2026-05-14*
