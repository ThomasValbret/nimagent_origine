# Sécurité — nimagent

> Ce document décrit le modèle de sécurité actuel, ses limites et les bonnes pratiques.

## Niveaux de sécurité

Définis dans `core/security.nim` :

| Niveau | Code | Comportement |
|--------|------|--------------|
| `secNone` | Aucune | Aucune validation (hors hooks personnalisés) |
| `secStandard` | Standard | Validation technique + HITL sur actions dangereuses |
| `secCognitif` | Cognitif | Réflexion LLM avant action + HITL sur actions dangereuses |
| `secAlways` | Toujours | HITL sur **toutes** les actions |

**HITL** = Human In The Loop (confirmation manuelle via stdin).

## Validation technique

`core/security.nim` fournit :
- **Path Traversal** : détecte `../`, `..\`, `%2e%2e` dans les chemins.
- **Chemins interdits** : `/etc`, `/root`, `/sys`, `/proc`, `C:\Windows\System32`, etc.
- **Injection de commandes** : détecte `;`, `&&`, `||`, `|`, `` ` ``, `$(`, `..`.
- **Fichiers sensibles** : `passwd`, `shadow`, `sudoers`, `ssh`, `id_rsa`.

### Limites connues

1. La détection est basée sur des **listes noires** (blacklist) et des sous-chaînes. Des variantes (`cl1ck`, `wr1te`, encodages multiples) peuvent passer.
2. Aucune **canonisation** de chemin (résolution des liens symboliques, normalisation absolue).
3. Pas de sandbox ou de chroot : l’agent tourne avec les mêmes droits que le processus parent.
4. `isDangerousAction` utilise des mots-clés en anglais ; les outils renommés peuvent contourner.

## Profils à risque

### profileComputerVision

Dans `agent_profiles.nim` :
- Désactive le harnais cognitif (`enableHarness` **non appelé**) pour économiser le contexte.
- Enregistre des outils OS : `mouse_click`, `keyboard_type`, `window_focus`, `enable_stealth`.
- `forceJson = true` : l’agent n’explique pas ses actions.

**Conséquence** : un agent en mode ComputerVision avec `secNone` peut exécuter des actions OS sans supervision. Toujours utiliser `secStandard` minimum sur ce profil.

## Cryptographie Post-Quantique

### ⚠️ AVERTISSEMENT CRITIQUE

`security/quantum_crypto.nim` est un **STUB / PLACEHOLDER**.

- Les clés sont générées avec `rand(256)` (PRNG non cryptographique).
- Aucune implémentation réelle de ML-KEM (Kyber) ou ML-DSA (Dilithium).
- Les commentaires `TODO` indiquent explicitement qu’il faut remplacer par `liboqs` ou une bibliothèque validée.

**NE PAS UTILISER EN PRODUCTION.** Ce module ne fournit aucune sécurité réelle.

## Bonnes pratiques

1. **Variables d’environnement** : stockez les clés API dans `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, etc. Ne les hardcodez pas.
2. **Niveau minimal** : utilisez `secStandard` par défaut. `secNone` est réservé aux environnements sandboxés.
3. **HITL** : en mode `secAlways` ou pour les outils OS, gardez le terminal sous surveillance.
4. **Hooks personnalisés** : chaînez toujours les hooks (`oldBefore = agent.hooks.beforeToolCall`) pour ne pas écraser une couche de sécurité précédente.
5. **Répertoire de travail** : restreignez l’agent à un workspace dédié ; évitez de l’exécuter en root.
6. **Mises à jour** : surveillez les mises à jour du SDK, notamment sur `core/security.nim` et `harness/integration.nim`.

## Rapporter une vulnérabilité

Ouvrir une issue avec le label `security` (dès que le repo est public).
