---
id: sdk-status
type: decision
last_updated: "2026-05-13"
---
# ADR-001: Statut du SDK nimagent

## Contexte
Le SDK nimagent est en développement actif. Certains modules sont stables, d'autres sont des prototypes.

## Décision
Utiliser une matrice de maturité explicite:
- ✅ Stable: API cohérente, compilable, utilisable
- 🟡 Alpha: structure OK, logique partielle, manque de tests
- ❌ Stub: non fonctionnel ou dangereux

## Modules ✅ Stable
Façade, Agent, Messages, Config, Providers (base, OpenAI, Ollama, LMStudio), Memory (basic, vector), Tools (registry, permissions), Runtime (errors)

## Modules 🟡 Alpha
Swarm, Harness, Cognitive, Memory (episodic, semantic, working, procedural, prospective, letta, m6)

## Modules ❌ Stub/Unsafe
Network/Server, UI/HumanInterface, Security/QuantumCrypto, BrowserAutomation (macro cassée)

## Conséquences
- Documenter le statut dans chaque fichier et dans le wiki
- Ne pas recommander le harnais en production
- Remplacer `quantum_crypto` par des bibliothèques validées avant toute utilisation

*ADR auto-générée.*
