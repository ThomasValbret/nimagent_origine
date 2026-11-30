# Passe 95 — Developer Cockpit Polish / UX Compression

## Objectif

Réorganiser le cockpit local pour rendre le flux de contrôle de l'agent lisible et évident. Jusqu'ici, les panneaux s'empilaient sans structure, obligeant le développeur à scroller continuellement pour rassembler le statut de la session, de la timeline de mission, et de l'environnement sécurisé (sandbox). L'objectif est d'appliquer une compression UX sans introduire aucune faille d'autorité.

## 1. Ce qui a été implémenté

### Architecture des 4 Zones
- **Top Status Bar** : Une barre persistante injectant les données de l'endpoint `/cockpit/status` (`Provider`, `Model`, `Session`, `Project`, `Mission`, `Safety`, `Alerts`).
- **Current Mission** : Regroupe les panneaux actifs de la boucle de mission (Timeline, Loop Controls, Approvals, Plan).
- **Project & Context** : Regroupe l'exploration et les index (Workspace, Sources, Views, RAG).
- **Diagnostics / Advanced** : Relègue les données complexes dans des accordéons repliables (Dry-run complet, Promotion, Trace Matrix, json brut).

### Nouvel endpoint (`GET /cockpit/status`)
Le `CockpitStatusReport` agrège (sans appel de LLM) les données critiques venant du plan, de la trace et de la timeline, en rédigeant par défaut toutes les informations volumineuses (diffs, patches) et sensibles (chemins sandbox).

## 2. Invariants de Sécurité ("Pas de plus de pouvoir, que du lisible")

- L'interface offre de multiples points de "vue" (collapsibles), mais ne dispose pas de nouveaux boutons de soumission ou d'actions asynchrones.
- Le test `test_front_cockpit_polish_static.nim` assure qu'aucun appel à `/patch/apply` ou `/command/run` n'a été inséré dans le JavaScript.
- Aucune exécution "batch" (ex: `autoApprove`, `executeAll`) n'a été introduite. Les approbations de patches requièrent toujours la validation individuelle de l'humain via la file des *Pending Approvals*.

## 3. Tests

Les vérifications ont été confirmées :
- `test_cockpit_status_aggregates_safe_fields`
- `test_cockpit_status_redacts_secrets`
- `test_cockpit_status_omits_patch_payload`
- `test_front_has_top_status_bar`
- `test_front_sections_are_grouped`
- `test_front_advanced_sections_are_collapsible`
- `test_front_no_execute_all`
- `test_front_no_raw_promote`

L'UX du Developer Cockpit est maintenant opérationnelle et adaptée pour superviser des agents autonomes sous strict embargo Zero-Trust.
