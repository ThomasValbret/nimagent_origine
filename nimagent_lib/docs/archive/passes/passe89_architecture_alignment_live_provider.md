# Passe 89 — Architecture Alignment & Live Provider Acceptance Matrix

## 1. Ce qui est conforme

À l'issue de cette passe, nous avons validé que l'état réel du dépôt correspond bien à l'architecture déclarée, en particulier l'architecture Zero-Trust :
- **Séparation des couches** : `assistant/` agit comme couche produit (orchestration) et `contextual_safety_runtime/` reste l'unique autorité pour les modifications système (patch, sandbox).
- **ProjectWorkspacePolicy** : Empêche avec succès l'accès à `.env` et bloque la manipulation en dehors du périmètre du projet.
- **RAG comme Indice (Hint)** : Le système de RAG (Project Rag Layer) est indexé pour guider le LLM, mais n'est pas utilisé comme "preuve" ou "évidence" dans l'évaluation sécuritaire. L'agent doit explicitement lire le fichier final (`wpRead`) s'il compte proposer un patch.
- **MissionLoop contrôlée** : Les tests d'invariants (`test_architecture_invariants.nim`) ont formellement validé que `mission_loop.nim` ne possède pas la capacité d'exécuter des commandes ni de promouvoir un patch par lui-même, il délègue cela au *ContextualSafetyRuntime*.
- **Tool-Call Adapter robuste** : Le système a été renforcé pour traiter les formats natifs OpenAI, JSON Markdown et les formats de tags Cogito sans s'effondrer sur des retours narratifs (Fallback).

## 2. Ce qui est seulement mocké

- **Provider Matrix dans les tests CI** : Dans les suites de tests standards (ex: `test_live_provider_acceptance_matrix.nim`), les interactions LLM restent mockées pour la vélocité et le déterminisme.
- **Démon HTTP en "Full-Featured"** : Certaines vérifications de session côté API sont allégées localement en l'absence de base de données distante réelle.
- **Sandbox Test Runner** : Bien que fonctionnelle, l'exécution `nim c -r` dans la sandbox est actuellement simple. Les cas de timeouts extrêmes (boucles infinies asynchrones non bornées par le compilateur) nécessitent un contrôle OS (`ulimit`/Cgroups) non implémenté.

## 3. Ce qui est BETA ou RC

L'alignement du statut (`MODULE_STATUS.md`) a clarifié que tout n'est pas `PRODUCTION`.
Sont marqués `BETA` ou `RC` (Release Candidate) :
- Le dossier `src/assistant/` dans son intégralité (MissionLoop, Workspace, RAG).
- Le `ContextualSafetyRuntime` (Sandbox, PatchProposal, MemoryGate).
- `ToolCallAdapter` et les différents drivers de providers non-OpenAI (`lmstudio.nim`, `ollama.nim`).

## 4. Ce qui est dangereux à promouvoir en Production

- **`allowPromotion: true` par défaut** : Exécuter l'agent de façon asynchrone avec ce paramètre activé outrepasse les barrières humaines. La `FinalPromotionGate` doit toujours imposer un arrêt (ApprovalCheckpoint) dans un contexte serveur.
- **Profils `Swarm` avec droits en écriture** : Un sous-agent ne doit jamais recevoir de permission de patch. L'escalade de privilège inter-agents est un risque majeur s'il n'est pas confiné via le profil par défaut (read-only).
- **L'accès au filesystem global** : Le `ProjectWorkspace` ne filtre pas encore systématiquement par Cgroups. Exposer ce système sur le cloud (hors Docker sécurisé) expose le serveur sous-jacent à des vecteurs de contournement subtils du chroot virtuel.

## 5. Les modules à ne plus utiliser dans le flux principal

Plusieurs modules ont été identifiés comme "Legacy" ou "MOCK" et ne doivent plus être exploités pour de l'autonomie moderne :
- **Harnais cognitif M1-M7** (`src/cognitive_harness/*`) : Leurs capacités de mémoire globale sans validation sont incompatibles avec l'approche Zero-Trust actuelle.
- **`src/reflexion/` (anciennes itérations)** : Les flux de réflexion asynchrone sans `ActionGate` sont obsolètes.
- **`src/companion/journal_manager.nim`** (dans le contexte agentique actif) : Ne doit pas interagir directement avec la boucle `MissionLoop`. Tout passe par le store sémantique et la `MemoryGate`.

## 6. Les prochaines priorités (Passe 90+)

1. **Intégration d'un Front-end asynchrone complet** : Connecter un dashboard React/Vue au Daemon HTTP pour exposer l'approbation humaine (Approval UI) via interface graphique.
2. **Persistence du RAG** : Indexer de vastes bases de code en tâche de fond et persister l'index vectoriel sur disque (SQLite Vector / Postgres) pour éviter le recalcul par session.
3. **Robustesse LLM-agnostique** : Certifier complètement `crow-9b-heretic-4.6` sur une suite d'Acceptance exhaustive (benchmarking des échecs de tool-calling).
