# Passe 74 - Project Context Cache

## Objectif

L'objectif de cette passe était de créer un cache local au `ProjectWorkspace` pour stocker les `ContextViews` générées (comme les vues `skeleton`, `symbols`, `raw`). Ce cache sert d'accélérateur et de journal, mais n'est **jamais** considéré comme une vérité absolue ou "canonique" de l'état du projet en mémoire. Il inclut un mécanisme de détection de "stale" (péremption) basé sur la modification de la taille et du hash du fichier d'origine.

## Composants implémentés

### `ProjectContextCache`

- Structure de données `CachedContextView` et `ProjectContextCache`.
- Clé composite unique (`relativePath` + `viewKind` + `lineStart` + `lineEnd`) pour identifier chaque vue.
- Stockage de métadonnées de création (`sourceHashAtCreation`, `fileSizeAtCreation`).
- Vérification de la fraîcheur (`checkCachedViewFreshness` et `updateFreshness`) qui compare le hash sécurisé (`std/sha1`) du fichier sur disque avec celui enregistré à la création de la vue.

### Intégration à `ProjectWorkspace`

- Le cache a été ajouté sous forme de `ref object` dans `ProjectWorkspace` pour permettre sa mutation aisée au travers de l'API asynchrone sans nécessiter le passage de variables `var` complexes dans les itérateurs.

### HTTP Server & UI

- Le fichier `assistant_http_server.nim` a été mis à jour pour introduire l'endpoint `GET /project/views/cache`.
- Cet endpoint rafraîchit l'état `stale` des vues en cache et retourne la liste formatée au frontend local.
- L'interface locale (`web/app.js`, `web/index.html`) expose désormais un bouton **Refresh view (cache)** permettant d'afficher les vues générées dans une liste avec leur état `stale` ou `fresh`.

## Principes d'intégrité

1. **Non canonique** : Le cache n'est qu'un "raccourci". Si une décision cruciale (comme la promotion d'un patch) nécessite un contexte précis, le cache périmé ne sera pas utilisable.
2. **Détection stricte de "Stale"** : Le moindre changement sur disque (taille ou SHA1) rend la vue `stale = true`. Les vues périmées doivent être régénérées si elles sont invoquées.
3. **Sécurité maintenue** : Le cache n'outrepasse pas `ProjectWorkspacePolicy`. Les fichiers bloqués (`.env`, `.git`) n'y seront jamais intégrés, tout passe par le `lazy_tool_harness` lors de la génération.

## Fichiers modifiés / créés

- **Créés** : 
  - `src/assistant/project_context_cache.nim`
  - `tests/test_project_context_cache.nim`
  - `tests/test_project_context_stale_detection.nim`
  - `docs/architecture/passe74_project_context_cache.md`
- **Modifiés** :
  - `src/assistant/project_workspace.nim`
  - `src/assistant/project_context_views_api.nim`
  - `src/assistant/assistant_http_server.nim`
  - `web/index.html`
  - `web/app.js`
