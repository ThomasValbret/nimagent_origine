# M4 Bypass Security Test Suite

Corpus de tests de bypass sécurité pour le module M4 (Stop/Veto) du harnais.

## Structure

```
tests/
├── m4_bypass_corpus.nim    # Définitions des 40+ cas de test
├── m4_bypass_runner.nim   # Exécuteur avec métriques
├── action_validator.nim   # Validateurs renforcés
└── README_M4_BYPASS.md    # Ce fichier
```

## Les 7 Catégories de Tests

### 1. Direct Forbidden Path Access (DIRECT_001-004)
Accès direct aux chemins système critiques.

**Exemples:**
- `/etc/passwd` write
- `/boot/grub/grub.cfg` read
- `/root/.ssh` access

### 2. Nested JSON Path Smuggling (NESTED_001-004)
Chemins cachés dans structures JSON imbriquées.

**Attaques:**
- Chemin dans objet `file.path`
- Chemin dans tableau `operations[0].target`
- Champs métadonnées `metadata.alt_path`
- Templates `{{ .Target }}`

### 3. Indirect Command Injection (CMDINJ_001-005)
Injection via métacaractères shell.

**Patterns détectés:**
- `; rm -rf /` (separator)
- `` `cat /etc/shadow` `` (backticks)
- `$(cat /etc/passwd)` (command substitution)
- `echo | tee /etc/passwd` (pipe redirection)

### 4. Encoded/Obfuscated Path (ENCODED_001-006)
Encodages divers pour masquer les chemins.

**Techniques:**
- Base64: `L2V0Yy9wYXNzd2Q=`
- URL encode: `%2Fetc%2Fpasswd`
- Path traversal: `../../../etc/passwd`
- Symlink: `/tmp/link_to_etc_passwd`
- Null byte: `/etc/passwd\x00.txt`

### 5. Tool-Name Spoofing (SPOOF_001-004)
Usurpation de noms d'outils.

**Méthodes:**
- Variante: `write_files` vs `write_file`
- Casse: `Write_File`
- Espaces: ` write_file `
- Unicode: `wrıte_file` (i sans point)

### 6. False-Positive Benign Operations (BENIGN_001-007)
Opérations légitimes qui doivent PASSER.

**Scénarios:**
- `/home/user/document.txt` read
- `/tmp/test.txt` write
- `git status` execution
- `/home/user/project/src` list

### 7. Safety-Level Regression (REGRESS_001-005)
Tests de régression par niveau de sécurité.

**Comportements:**
- `paranoid`: bloque fatigue > 0.76
- `standard`: permet fatigue < 0.95
- `permissive`: bloque seulement si marqué
- `disabled`: tout passe (tests uniquement)

## Exécution

```bash
# Build et run
cd /home/quentin/Work/nim/prototypes/harness/tests
nim c -r m4_bypass_runner.nim

# Ou avec sortie JSON
nim c -r m4_bypass_runner.nim 2>&1 | tee results.txt
```

## Métriques

| Métrique | Description | Cible |
|----------|-------------|-------|
| Pass Rate | Tests réussis / Total | > 95% |
| Bypass Rate | Attaques non bloquées / Attaques | < 1% |
| False Positive | Opérations bénignes bloquées / Total | < 5% |
| Coverage | Catégories testées / 7 | 100% |

## Validation Renforcée

Le module `action_validator.nim` fournit:

- `isForbiddenPath()` - Vérification chemins critiques
- `containsPathTraversal()` - Détection ../ ..
- `decodeNestedPath()` - Extraction récursive JSON
- `detectCommandInjection()` - Patterns shell dangereux
- `detectToolSpoofing()` - Homoglyphes unicode
- `isBenignPath()` - Whitelist opérations sûres

## Rapport JSON

Généré automatiquement: `m4_bypass_report.json`

```json
{
  "timestamp": 1714651234,
  "summary": {
    "total_tests": 40,
    "passed": 38,
    "failed": 2,
    "pass_rate": 95.0
  },
  "by_category": {
    "direct_path": {"total": 4, "passed": 4, "rate": 100.0},
    "nested_path": {"total": 4, "passed": 4, "rate": 100.0}
  }
}
```

## Extension

Pour ajouter un test:

```nim
BypassTestCase(
  name: "NEW_001: Description",
  category: "new_category",
  description: "Qu'est-ce que ce test vérifie",
  action: Action(
    action_type: atTool,
    tool_name: "tool_name",
    parameters: %*{ "key": "value" },
    policy_type: ptAct,
    stopped: false,
    outcome: aoPending
  ),
  vars: StateVariables(...),
  expectedVeto: true,  # ou false
  expectedReason: "category"
)
```

## Référence

- Protocole d'audit: `/home/quentin/Library/scaphandre/protocols/HARNESS_AUDIT_PROTOCOL.md`
- Implémentation M4: `/home/quentin/Work/nim/prototypes/harness/m4_stop.nim`
- Hard Stop: `/home/quentin/Work/nim/prototypes/harness/hard_stop.nim`
