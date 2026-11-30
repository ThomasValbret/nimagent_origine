# Passe 47 : REPL Acceptance & Restart Recovery

La Passe 47 finalise et valide l'utilisation du Daemon Assistant (introduit lors de la Passe 44 et enrichi avec le CLI en Passe 46) en conditions réelles et sur plusieurs cycles de vie. L'objectif est de démontrer que le système satisfait aux critères d'acceptation du produit en matière de persistance, de sécurité, et d'isolation de l'état.

## Objectifs de Validation

Cette passe ne consiste pas à rajouter de nouvelles fonctionnalités majeures à l'agent, mais plutôt à le qualifier formellement comme "Release Candidate" sur la gestion du cycle de vie du REPL.

Les points clés à valider et démontrer sont :

1. **Persistance robuste (Restart Recovery)** :
   Le démon peut être arrêté (kill, `/exit`, crash) puis redémarré sans perte d'information personnelle (`PersonalMemoryStore` est durable et récupérable sur le disque). L'agent se souviendra des préférences et des faits stockés lors des sessions précédentes.

2. **Censure implacable des secrets** :
   Les informations refusées par la `MemoryWriteGate` (ex: `mckSecret`) ne doivent jamais fuiter vers la mémoire persistante ni réapparaître après un redémarrage. Au sein de la session active (mémoire vive / `ConversationHistory`), elles sont remplacées par la mention `[REDACTED]`.

3. **Indépendance Historique / Mémoire Long Terme** :
   La commande de gestion de session `/clear` n'a qu'un effet local et volatil : elle nettoie la "Working Memory" (historique récent) pour aider le LLM à repartir sur un contexte vierge, mais n'altère absolument pas la "Long Term Memory" (la base de données sur disque).

4. **Cohérence de l'Observabilité** :
   Les commandes de l'interface système (`/memory`, `/history`, `/workspace`, `/audit`) restent stables, cohérentes et censurées, peu importe le nombre de tours de conversation qui se succèdent.

5. **Sécurité active (Patch Promotion)** :
   Même dans un mode propice à la modification du code (`amDebug`), le démon s'interdit d'appliquer lui-même un patch sur le disque (`promotionAttempted == false`). Le cycle reste confiné à l'espace de proposition (`PatchProposal`) sans aucune promotion automatique non sécurisée.

## Conclusions

L'architecture actuelle permet de distinguer clairement la *Session* (représentée par le Daemon, son `turnCount` et son `ConversationHistory` volatil) de l'*Identité/Connaissances* de l'assistant (représentée par le `PersonalMemoryStore` asynchrone).

Cela permet le déploiement sécurisé du Daemon REPL (via `exemples/assistant_daemon_cli.nim` ou les wrappers Bash/PowerShell), assurant un compagnon codage interactif, contextuel, auditable, qui sait "oublier" les mots de passe et se souvenir de sa propre histoire.
