# Architecture: Passe 83 — Project RAG Layer

## Objectif
Implémenter une couche de recherche cognitive "RAG" (Retrieval-Augmented Generation) sur le projet en cours, pour faciliter l'exploration de code et l'analyse documentaire par les Swarm Profiles, **tout en conservant des garanties de sécurité strictes contre l'utilisation des résultats de recherche comme preuves canoniques (patch)**.

## Sécurité & Contraintes "Zero Trust"
1. **Scope Borné** : L'indexation est strictement limitée aux fichiers validés par la `ProjectWorkspacePolicy`. Les dossiers/extensions exclus (`.env`, `.git/`, `nimcache/`) sont sciemment ignorés à la source, annihilant tout risque d'exfiltration de secrets via l'index RAG.
2. **Pas de Raw Massif** : L'index ne stocke que des squelettes ou des morceaux symboliques (`prcCodeSkeleton`, `prcSymbol`), minimisant l'exposition cognitive aux tokens critiques.
3. **Hypothèse vs. Preuve** : Les vues renvoyées par le RAG ont la garantie `nonCanonical = true` et `ragUsedAsEvidence = false`. Le RAG génère un `ContextView` de type `cvHypothesis` (`lsLossy`), ce qui satisfait aux besoins exploratoires mais déclenche systématiquement un `ppsNeedsRaw` par le `PatchValidator`. Il est structurellement impossible qu'un patch s'appuie uniquement sur un résultat de recherche RAG sans lire le fichier source canonique au préalable.
4. **Invalidation (Stale)** : À la création d'un résultat de recherche (`searchRagIndex`), un contrôle de hachage est effectué avec le hash de modification (`lastWriteTime`) du fichier courant en temps réel, garantissant le déclenchement de la balise `[STALE]` si le développeur a modifié le fichier depuis le dernier index `buildRagIndex`.

## Composants
- `src/assistant/project_rag_index.nim` : Logique interne RAG (Chunks, Hash Checks).
- `src/assistant/project_rag_provider.nim` : Formatage en `ContextView` non-canonique (`cvHypothesis`).
- `src/assistant/assistant_http_server.nim` :
  - `POST /project/rag/build`
  - `GET /project/rag/search`
  - `GET /project/rag/status`

## Cockpit Frontend
Le dashboard expose un nouveau bouton `Build Index` pour construire l'index en mémoire de la session courante. Le composant interactif **Project Search** permet la requête sémantique directe et met en évidence la nature non canonique et "stale" (si détectée) par des badges UI visuels (`STALE`, `NON-CANONICAL`).
