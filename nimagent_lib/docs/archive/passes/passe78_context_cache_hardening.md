# Passe 78 — Project Context Cache Hardening & Refresh Semantics

## Objectif

Durcir la sémantique du cache des ContextViews pour garantir l'intégrité du débogage projet.
- Implémenter des mécanismes de détection et de rafraîchissement explicite (et non silencieux) pour les vues obsolètes (stale).
- Sécuriser les API de débogage pour empêcher l'utilisation de preuves stale dans le pipeline de patch ou d'approbation.
- Ajouter des points de terminaison HTTP (`/refresh`, `/invalidate-stale`, `/stale`) pour une gestion granulaire du cache.
- Garantir le respect strict des politiques de workspace (`ProjectWorkspacePolicy`) lors de chaque rafraîchissement.

## Architecture & Mécanismes Implémentés

### 1. `ContextCacheDecision` & `ContextCacheRefreshStatus`

Le module `project_context_cache.nim` a été enrichi pour modéliser précisément l'état de fraîcheur des vues mises en cache via de nouveaux types :
- `ContextCacheDecision` : Modélise la décision de cache (HitFresh, HitStale, Miss) et inclut le `ContextView` si disponible.
- `ContextCacheRefreshStatus` : Modélise le statut d'un rafraîchissement (Refreshed, Denied, ForbiddenPath).

Ces types permettent à la logique de la sandbox de rejeter un patch reposant sur une vue *stale*, bloquant ainsi d'éventuelles compromissions.

### 2. Procédures de Sécurité : `requireFreshView` et `invalidateStaleViews`

- **`requireFreshView`** : Cette procédure prend un chemin (`path`) et un `viewKind` (ex. cvRaw, cvSkeleton) et s'assure que la vue n'est pas expirée (taille de fichier modifiée, hash du fichier modifié).
- **`invalidateStaleViews`** : Parcourt toutes les vues d'un `ProjectWorkspace` donné, compare le hash du fichier disque avec le hash stocké dans le `ContextView`, et marque le champ `stale` à `true` si une modification externe a eu lieu.
- **`staleViewsForPath`** : Retourne une liste des vues identifiées comme "stale" pour un chemin spécifique, permettant un audit ciblé.

### 3. API de Rafraîchissement HTTP & Frontend

L'interface web (`web/app.js` et `web/index.html`) intègre des points d'accès spécifiques :
- Un bouton `[Refresh]` apparaît à côté de chaque vue marquée comme *stale* dans la section *Context Views*.
- Un bouton `Invalidate all stale` permet d'exécuter `POST /project/views/invalidate-stale`.
- L'appel de rafraîchissement invoque `POST /project/views/refresh` (déclaré dans `assistant_http_server.nim`), qui reconstruit la vue avec le contenu disque récent, **uniquement si la politique `ProjectWorkspacePolicy` l'autorise encore**.

### 4. Tests de Robustesse

Les suites de tests ajoutées garantissent l'infaillibilité du système :
- `tests/test_project_context_cache_hardening.nim` : Vérifie que le rafraîchissement d'un fichier devenu interdit (`ForbiddenPath`) est rejeté, et que les bornes de lignes (`cvRawRange`) sont conservées lors de la regénération de la vue.
- `tests/test_http_project_context_refresh.nim` : Moke le serveur HTTP pour valider que le *path traversal* (ex. `../outside.nim`) échoue correctement lors du rafraîchissement.
- `tests/test_front_context_refresh_static.nim` : S'assure que le bouton "Refresh" est bien présent et qu'aucune action hors-sujet (ex. "Read All") n'a été rattachée au workflow de rafraîchissement.

## Statut
- **Complété** : Détection de l'obsolescence, API de rafraîchissement sécurisée, tests hostiles de vérification.
- **Suivant** : Poursuivre avec la vérification des comportements de la promotion (PatchPromotionPlan) et les politiques de validation finales.
