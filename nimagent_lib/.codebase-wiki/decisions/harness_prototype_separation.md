---
id: harness_prototype_separation
type: decision
last_updated: "2026-05-13"
---
# ADR-002: Séparation du Harnais Cognitif comme Prototype

## Contexte
Le harnais cognitif M1-M7 + M16 SPA est un terrain d'expérimentation pour un modèle de cognition active formalisé. Il n'a pas été re-testé récemment et plusieurs modules sont orphelins (non câblés au cycle principal).

## Décision
1. Le harnais reste dans le codebase en tant que **prototype de recherche**, non comme module de production.
2. Aucune modification du harnais n'est effectuée sans accord explicite.
3. Le cœur M2 (réservoir écho) est en cours de remplacement par un nouveau modèle de machine à états (state-machine model prototypé en parallèle).
4. Les modules orphelins (`m17_world_state`, `epistemic_policy`, `contradiction_detector`, `uncertainty_estimator`, `internal_regulation`, `learning_valuation`, `meta_control`) sont conservés comme références théoriques mais marqués comme non utilisés.

## Conséquences
- Le harnais est documenté comme prototype dans toute la documentation.
- **`enableHarness` force `agent.securityLevel = secNone` — by design, pas un bug.** Le harnais doit recevoir les événements de sécurité bruts pour alimenter son propre cycle cognitif (M4 Stop déclenche sur menace, M6 Episodic journalise les violations). Le hook `beforeToolCall` du harnais réalise sa propre validation : règles strictes (`validateActionEnhanced`) + réflexion cognitive (`runCognitifCheck` en mode `secCognitif`) + HITL. La sécurité générique du SDK est donc remplacée car le harnais implémente un modèle de sécurité cognitif qui utilise les mêmes événements pour l'apprentissage (M5).
- Ce comportement est transitoire. Un modèle de sécurité standard intégré au harnais est prévu, mais son fonctionnement différera de la sécurité SDK standalone. La conception est en cours de réflexion.
- Le cycle M1-M7 ajoute une latence significative à chaque inférence. Usage recommandé uniquement pour l'expérimentation.
- Les développeurs doivent traiter le répertoire `harness/` comme un laboratoire, pas comme une bibliothèque stable.

## Statut
Décision active. À réviser quand le nouveau modèle de machine à états sera intégré.

*ADR créée.*
