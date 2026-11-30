# Passe 80 — Promotion UI & Observability

## Objectif

L'objectif de cette passe est de rendre visible la décision finale du `FinalPromotionGate` dans l'interface utilisateur (frontend) de NimAgent, tout en garantissant de manière absolue que le frontend ne détient aucun pouvoir décisionnel ou constructeur sur le patch final. Le but est de séparer clairement l'approbation logique de la sécurité technique.

## Implémentations Clés

### 1. `PromotionObservabilityReport`
Nous avons introduit une nouvelle structure dans le backend (`src/assistant/promotion_observability.nim`) qui résume l'issue de la `FinalPromotionGate` de manière transparente et "safe" :
- `decision` : Explicite pourquoi une promotion a été autorisée ou rejetée.
- `workspaceHashChecked` & `projectBoundaryChecked` : Indicateurs de conformité des conditions techniques préalables.
- `tokenConsumed` : Indique si le jeton d'approbation a bien été invalidé (uniquement en cas de succès).
- `backupCreated` : Indique si le processus de sauvegarde pré-promotion s'est exécuté avec succès.

Ce rapport est généré et stocké dans le daemon actif (`lastPromotionReport`) à chaque fois qu'une promotion finale est évaluée.

### 2. API `GET /promotion/last`
Cet endpoint expose le dernier `PromotionObservabilityReport`. Contrairement au module de test du dry-run, il ne retourne **aucun** contenu brut (pas de diff, pas de raw patch, pas de full paths autres que les target paths simplifiés). Il est purement informatif.

### 3. Interface Cockpit Front-End
Le fichier `web/index.html` a été enrichi d'un panneau **Promotion Safety**. Ce panneau sollicite `/promotion/last` et affiche visuellement chaque verrou technique et sa validation (ou échec).

Un bouton **[Finalize approved patch]** (et non "Promote") a été ajouté au panneau `Debug Dry-run` (lorsqu'un token d'approbation non consommé est disponible). Ce bouton :
- N'envoie **jamais** de patch ou de chemin.
- Soumet uniquement l'ID de la session et le jeton d'approbation à `POST /promotion/finalize`.

## Sécurités
- L'interface ne possède volontairement aucune route "Apply Patch" ni "Run Command" générique.
- Le flux de promotion repose entièrement sur la confiance du backend dans sa propre chaîne de validation (Patch Review -> Sandbox -> Final Promotion Gate). Le frontend n'est qu'un afficheur d'état.

## Tests et Validation
- `test_promotion_observability.nim` : Vérifie la corrélation logique des résumés de promotion en cas de succès ou d'échec de la Gate.
- `test_http_promotion_observability.nim` : S'assure que l'endpoint HTTP masque les secrets et ne renvoie aucune donnée non prévue.
- `test_front_promotion_static.nim` : Valide l'absence des mots-clés interdits et de structures de contournement dans les payloads du frontend (app.js).
