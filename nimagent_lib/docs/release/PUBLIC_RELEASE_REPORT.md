# PUBLIC RELEASE REPORT — nimagent_lib v0.1.0-beta.1

Ce rapport documente la publication de la version `v0.1.0-beta.1` sur GitHub et certifie l'acceptance de son installation et de son exécution dans un environnement client distant.

---

## 1. Métadonnées de Release

* **Dépôt public** : [Tr1umV1RAT/nimagent_lib](https://github.com/Tr1umV1RAT/nimagent_lib)
* **Tag de version** : [v0.1.0-beta.1](https://github.com/Tr1umV1RAT/nimagent_lib/releases/tag/v0.1.0-beta.1)
* **Commit de release** : `1951cc7dd7a778c4945b5c64bc865c429f06a8ea`
* **URL de la release** : [GitHub Pre-release v0.1.0-beta.1](https://github.com/Tr1umV1RAT/nimagent_lib/releases/tag/v0.1.0-beta.1)
* **SHA-256 public** (tarball de release) : `5e12c670b5bf25a97be737e8e7726304a09b6c9f4730d76f5da1d86a5424c622`

---

## 2. Statut de la CI (GitHub Actions)

La validation automatisée a été exécutée et s'est terminée avec succès sur l'ensemble des cibles de portabilité :
* **Linux (ubuntu-latest)** : [CI Run #27567663739](https://github.com/Tr1umV1RAT/nimagent_lib/actions/runs/27567663739) — **SUCCÈS (Vert)**
* **Windows (windows-latest)** : [CI Run #27567663739](https://github.com/Tr1umV1RAT/nimagent_lib/actions/runs/27567663739) — **SUCCÈS (Vert)**
* **Release Check (ubuntu-latest)** : [Release Check Run #27568140245](https://github.com/Tr1umV1RAT/nimagent_lib/actions/runs/27568140245) — **SUCCÈS (Vert)**

---

## 3. Fichiers et Modules du Package

Avec `srcDir = "src"` et `installExt = @["nim", "md"]` dans le manifest `nimagent.nimble`, les modules et ressources Markdown de prompts suivants sont formellement installés et distribués dans le package :

* **API de Façade Publique** :
  - `src/nimagent.nim` (point d'entrée réexportant sélectivement la façade)
  - `src/nimagent/public_api.nim`
  - `src/nimagent/public_types.nim`
  - `src/nimagent/public_errors.nim`
* **Cœur de l'Assistant et Moteurs** :
  - `src/assistant/` (assistant_daemon, background_jobs, RAG, mission, etc.)
  - `src/providers/` (qualification et connecteurs OpenAI, Anthropic, Gemini, Mock, LMStudio)
  - `src/memory/` (stockage sémantique SQLite, mémoire personnelle)
  - `src/swarm/` (acteurs d'essaim, orchestrateur, droits d'action, et chargeur de ressources prompts)
  - `src/validation/` (validation de JSON schéma et tool calls)
  - `src/contextual_safety_runtime/` (sandboxing et application sécurisée de patchs)
  - `src/crypto/` (Kyber et outils cryptographiques)
  - `src/core/` (types et utilitaires de sécurité)
  - `src/tools/` (outils système, MCP et calculateurs)
* **Ressources de prompts Swarm (.md)** :
  - `src/prompts/roles/coder.md`
  - `src/prompts/roles/coordinator.md`
  - `src/prompts/roles/optimizer.md`
  - `src/prompts/roles/tester.md`
  - `src/prompts/roles/gatekeeper.md`
  - `src/prompts/roles/architect.md`
  - `src/prompts/roles/librarian.md`
  - `src/prompts/roles/reviewer.md`
  - `src/prompts/roles/researcher.md`
  - `src/prompts/roles/debugger.md`

### Statut des Répertoires Expérimentaux et Legacy
Pour des raisons d'historique et de compilation de la suite de tests unitaires complète, les répertoires suivants sous `src/` sont **volontairement inclus dans la distribution Nimble en tant que modules expérimentaux** :
* `src/cognitive_harness/` (Orchestrateur cognitif expérimental M1-M8)
* `src/companion/` (Compagnon interactif et prompts styles)
* `src/web/site/semantic-pointer/` (Serveur d'administration et DB sémantique web locale)
* `src/workspace/` (Rapports de revue historiques et scripts poétiques)

---

## 4. Résultats des Tests d'Acceptance Distante

Le dépôt et l'archive publique ont fait l'objet d'une acceptance complète :

1. **Installation Distante** :
   Le package a été désinstallé localement puis installé avec succès depuis l'URL GitHub et le tag public de release :
   ```bash
   nimble install -y "https://github.com/Tr1umV1RAT/nimagent_lib.git@#v0.1.0-beta.1"
   ```
2. **Smoke Test du Consommateur Externe** :
   Compilation réussie et exécution valide d'un script client important le package global installé :
   ```nim
   import nimagent
   # Vérification de l'initialisation et du chat avec Mock provider
   ```
3. **Vérification du Chargement des Prompts Swarm** :
   La commande `/review coder` a été exécutée par l'assistant client témoin, prouvant que les fichiers prompts Markdown embarqués (`coder.md`) sont correctement résolus et chargés à l'exécution depuis le chemin d'installation Nimble global.
4. **Validation de l'Archive Publique** :
   L'archive `nimagent-0.1.0-beta.1.tar.gz` a été téléchargée depuis les ressources de la GitHub Release publique et auditée avec succès par le script `verify_release_archive.sh` (checksum SHA-256 valide, manifest identique et hygiène de dépôt préservée).

---

## 5. Limitations Observées

* **RAG Contextuel** : Limité à l'orientation cognitive de l'agent vers les fichiers pertinents, interdit pour l'approbation formelle de correctifs.
* **Privilèges de Façade** : La façade publique applique un principe de moindre privilège absolu. L'écriture en dehors du bac à sable `/tmp/` requiert un token explicite d'autorisation humaine.
* **Consensus Swarm** : Le transport réseau de consensus (`m8_consensus`) est bridé par défaut sur l'interface de boucle locale `127.0.0.1`.
* **Dépendance Compile-Time** : Le compilateur a besoin d'accéder aux templates de prompts au moment de la compilation du projet client.
