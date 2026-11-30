# Passe 52 : Front-end Local Minimal

La Passe 52 introduit une interface utilisateur graphique web (*web UI*) qui consomme l'API HTTP locale construite à la Passe 51.

## Objectif

L'objectif est d'offrir une expérience utilisateur confortable ("cockpit") sans pour autant introduire de vulnérabilités, d'autonomie non désirée ou de duplication de code métier côté navigateur. Le navigateur n'est qu'un afficheur asynchrone des informations du `AssistantDaemon`.

## Contraintes Respectées

- **Local-Only** : L'interface web et le serveur HTTP qui la sert sont limités à `localhost` (`127.0.0.1`).
- **Logique Minimaliste** : `app.js` est dépourvu de logique décisionnelle. Il effectue de simples requêtes `fetch()` asynchrones.
- **Sécurité d'API Key** : Le front-end ne connaît *jamais* la clé API, et ne la réclame pas. Il s'appuie sur le daemon qui lui la récupère de l'environnement système (`NIMAGENT_API_KEY`).
- **Zéro Endpoint Externe** : Le front-end communique exclusivement avec `http://127.0.0.1:8080`. Aucune ressource externe ou CDN n'est interrogée pour garantir une confidentialité totale (même le framework CSS est inexistant, au profit d'un design vanilla local).
- **Architecture de Lecture-Écriture Bornée** : Seul l'endpoint `POST /chat` est appelé pour interagir avec le LLM. Il n'y a aucune fonctionnalité "d'édition libre de mémoire" ; la mémoire se constitue et se lit uniquement via la boucle conversationnelle et les mécanismes de filtrage en arrière-plan (`Gate` & `Commit`).

## Anatomie du Front-End

L'interface se découpe en 5 zones statiques :
1. **Chat** : L'historique des interactions avec le résumé des règles LLM appliquées (`mode`, `memoryGateDecision`, `memoryCommitStatus`).
2. **Status** : L'état général du daemon (fournisseur, modèle, verrous de patch `Promo`).
3. **Audit** : L'affichage brut de la dernière trace de décision asynchrone (`/audit/last`).
4. **Workspace** : Le résumé du dernier contexte reconstitué (`/workspace/last`).
5. **Mémoire (Recherche)** : Le mini-moteur de recherche pour filtrer les mémoires de long-terme (`/memory/search`).

## Tests Statiques

Les tests valident que le front-end n'embarque aucun code malveillant ou "trop ambitieux" (vérification lexicale de `app.js` et `index.html`) pour garantir qu'aucune promotion réseau ou usurpation n'est hardcodée.
