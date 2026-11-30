# Publication File Policy

Ce document définit les règles de gestion des fichiers locaux de développement et d'automatisation afin d'éviter qu'ils ne polluent le dépôt de production public.

## 1. Fichiers exclus de la publication

Les répertoires et fichiers de développement suivants ne doivent jamais être suivis par Git dans les branches publiques stables, ni être inclus dans le tarball de distribution final :
- `release-bundle/` : Contient les archives d'export `.tar.gz`, manifests et checksums générés par les scripts de release.
- `.quarantine/` : Fichiers isolés par les scripts de nettoyage automatique de sécurité.
- `backups/` : Fichiers de sauvegarde générés localement ou par l'éditeur.
- `.nimagent/` : Dossier contenant l'état d'exécution et les tokens d'approbation locaux de l'agent.
- `.remember/` : Fichiers de cache de mémoire persistante locale.
- `nimcache/` : Fichiers intermédiaires de compilation générés par le compilateur Nim.

Ces répertoires sont formellement configurés dans le fichier `.gitignore` racine.

## 2. Fichiers exclus de la documentation principale

Les journaux et plans de développement ne doivent pas apparaître dans la table des matières de la documentation publique principale :
- `lab_notebook.md` : Journal d'ingénierie de l'agent listant chronologiquement les passes et les modifications.
- `task.md` : Liste de tâches et liste de contrôle active de la passe en cours.
- `walkthrough.md` : Rapport de complétion technique de la passe.

Ces trois fichiers sont strictement à usage local pour le développeur (ou l'agent IA) et ne doivent pas être liés par le `README.md` principal pour les utilisateurs finaux.
Le script de build `scripts/build_release_candidate.sh` supprime explicitement ces fichiers lors de la génération de l'archive tarball pour s'assurer qu'aucun artefact de travail n'est distribué.
