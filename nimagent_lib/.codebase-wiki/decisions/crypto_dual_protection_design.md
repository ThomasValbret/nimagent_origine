---
id: crypto_dual_protection_design
type: decision
last_updated: "2026-05-13"
---
# ADR-003: Double Protection Cryptographique

## Contexte
Le SDK doit protéger les données au repos (fichiers mémoire) et les communications. Le développeur souhaite une architecture à double protection: cryptographie symétrique (AES-256) + chiffrement du code source au moment de la compilation (code cipher).

## Décision
1. **Placeholder API PQC** (`security/quantum_crypto.nim`): sert de contrat d'interface ML-KEM / ML-DSA / SPHINCS+. Ne fournit aucune sécurité réelle (clés générées par PRNG). Les commentaires `TODO` indiquent explicitement qu'il faut remplacer par `liboqs` ou une bibliothèque validée.
2. **Crypto conditionnelle réelle** (`harness/kyber_crypto.nim`): active uniquement avec `-d:useKyber`. Implémente Kyber-768 + dérivation AES-256 via SHA3-256. Dépend de `nim_kyber` et `nimcrypto`.
3. **Crypto adaptative V1-V5** (`harness/cognitive_crypto.nim`): active avec `-d:useKyber`. Change la politique de chiffrement selon l'état cognitif (V3 fatigue, V4 menace, V5 urgence).
4. **Stub AES sans nimcrypto** (`harness/encryption.nim`): encode en base64 seul si `nimcrypto` n'est pas installé. Sert de fallback pour compilation sans dépendance externe.
5. **Code cipher**: l'intention est de crypter le fichier source Nim lors de la compilation (double protection: clé AES-256 + code cipher). Le mécanisme d'intégration au compilateur n'est pas encore implémenté.

## Conséquences
- `security/quantum_crypto.nim` ne doit jamais être présenté comme sécurisé. Il est un contrat d'interface.
- Pour une sécurité réelle, compiler avec `-d:useKyber` et lier `nim_kyber` + `nimcrypto`.
- `encryption.nim` (stub) permet la compilation mais ne fournit aucune protection réelle. Les opérateurs sont prévenus par la variable `stub_mode` dans les stats d'audit.
- L'absence de `.nimble` empêche de déclarer `nimcrypto` comme dépendance. C'est un problème connu.

## Statut
Décision active, implémentation partielle. Le placeholder PQC restera jusqu'à intégration de `liboqs` ou équivalent.

*ADR créée.*
