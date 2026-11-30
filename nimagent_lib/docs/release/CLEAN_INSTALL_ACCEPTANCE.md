# CLEAN_INSTALL_ACCEPTANCE — Rapport d'Acceptance de Clone et d'Installation Propre

> **Module** : `nimagent_lib`  
> **Script d'automatisation** : [`scripts/clean_clone_acceptance.sh`](file:///home/quentin/Work/nim/nimagent_lib/scripts/clean_clone_acceptance.sh)  
> **Suites de Tests associées** : [`tests/test_clean_install_package.nim`](file:///home/quentin/Work/nim/nimagent_lib/tests/test_clean_install_package.nim), [`tests/test_external_consumer_smoke.nim`](file:///home/quentin/Work/nim/nimagent_lib/tests/test_external_consumer_smoke.nim)

---

## 1. Objectif du Test d'Acceptance

Pour qu'une bibliothèque puisse être distribuée via Nimble, elle doit pouvoir être installée de manière autonome et consommée par n'importe quel projet externe sans dépendances vis-à-vis :
- Des caches locaux de compilation (`nimcache/`).
- Des répertoires de sauvegarde (`backups/`) ou de quarantaine (`.quarantine/`).
- Des banques de données mémoires et fichiers de configuration locaux (`.nimagent`, `.remember/tmp`).
- Des chemins relatifs internes au dépôt (tels que `import ../src/nimagent`).

---

## 2. Déroulement de la Validation Automatisée

Le processus d'acceptance est entièrement automatisé par le script `scripts/clean_clone_acceptance.sh` :

1. **Création d'un Espace de Travail Neutre** : Un dossier temporaire (`/tmp/nimagent-pkg-XXXXXX`) est créé pour isoler le package.
2. **Extraction Strictement Git-tracked** : Seuls les fichiers indexés par Git sont copiés dans le dossier de packaging :
   ```bash
   git ls-files -z | tar --null -T - -c | tar -x -C "$TEMP_PKG_DIR"
   ```
3. **Audit Statique de Contamination** : Le script vérifie l'absence absolue de dossiers de développement ignorés (`backups`, `.quarantine`, `.pi`, `logs`, etc.).
4. **Désinstallation des versions système existantes** : `nimble uninstall -y nimagent` pour éviter toute collision.
5. **Installation Propre** : Exécution de `nimble install -y` dans le clone propre pour enregistrer la bibliothèque globalement.
6. **Consommateur Externe Témoin** :
   - Création d'un dossier temporaire consommateur tiers (`/tmp/nimagent-consumer-XXXXXX`) en dehors du dépôt.
   - Création d'un script de test minimal `main.nim` important uniquement `import nimagent`.
   - Exécution de `nim c -r main.nim` sans aucun commutateur de chemin (`--path`), prouvant que la résolution se fait via le package Nimble installé.
7. **Acceptance de la Compilation des Exemples** :
   - Copie du sous-répertoire `examples/` dans le dossier consommateur.
   - Compilation et analyse syntaxique (`nim check`) de l'intégralité des exemples `ex01_*.nim` à `ex09_*.nim` en résolvant `nimagent` de manière globale.
8. **Nettoyage** : Désinstallation globale du package et suppression des dossiers temporaires.

---

## 3. Critères d'Acceptation Requis

| Critère | Mode de vérification | Statut attendu |
|---------|----------------------|----------------|
| Zéro contamination | Audit de répertoire temporaire | **Validé** (Pas de backups, .quarantine ou logs) |
| Manifeste valide | `tests/test_clean_install_package.nim` | **Validé** (Méta-données et dépendances conformes) |
| Consommation externe | `tests/test_external_consumer_smoke.nim` et script bash | **Validé** (Compilation sans `--path`) |
| Exemples conformes | Compilation globale des exemples `ex01` à `ex09` | **Validé** (Aucun import relatif de chemin vers `../src`) |
| Nettoyage propre | `nimble uninstall` réussi | **Validé** |
