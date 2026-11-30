# Passe 50 : Local TUI / Interactive Console

La Passe 50 marque la création d'un "cockpit local" textuel (TUI - Text User Interface) destiné à visualiser et interagir avec l'AssistantDaemon. Elle résout le besoin d'observabilité sans ajouter la complexité réseau, d'authentification ou multi-session propre à une API HTTP.

## Objectif du Cockpit Local

Jusqu'à la Passe 49, l'interaction se faisait via des commandes CLI isolées. La TUI permet d'obtenir un "dashboard" continu qui affiche en temps réel :
1. **L'état général (Status)** : le fournisseur actif, le modèle, le nombre de tours et le verrouillage des promotions.
2. **Le contexte récent (Chat)** : les derniers messages échangés.
3. **Le dernier diagnostic (Audit & Workspace)** : permet d'auditer le comportement agentique (décisions mémoires et patchs).
4. **La mémoire en cours** : une vue rapide de la mémoire personnelle.

L'objectif est d'avoir un outil de contrôle transparent : pas d'autonomie rajoutée au niveau de l'interface, simplement de la restitution visuelle.

## Conception Technique

1. **Pseudo-Panel Sans Dépendance Lourde**
   Afin de conserver la boucle de développement réactive, l'interface utilise des boîtes textuelles simples et l'effacement de console (ANSI `\e[H\e[2J`). Cela évite de lier le projet à des bibliothèques Ncurses complexes dans un premier temps.
   
2. **Réutilisation des Commandes CLI (`assistant_cli_commands.nim`)**
   La TUI *ne duplique pas* la logique métier d'extraction de données. Elle formate visuellement les sorties des commandes introduites en Passe 49 (`/status`, `/workspace last`, `/audit`, `/memory`).

3. **Protection Intacte des Secrets**
   Tout l'affichage (que ce soit l'audit, la config ou la mémoire) transite par les filtres stricts. La TUI n'est donc pas une vulnérabilité potentielle pour `NIMAGENT_API_KEY`.

## Tests d'Architecture

Le module de tests `test_assistant_tui_state.nim` s'assure que :
- **Pureté du rendu** : Appeler les fonctions de rendu ne modifie pas l'état du backend ni n'écrit de fausses mémoires dans le `PersonalMemoryStore`.
- **Rétention des contraintes locales** : L'état du patch pipeline reste par défaut désactivé (`enablePromotion == false`) même affiché par la TUI.
- **Masquage des clés** : Aucun risque d'inclusion du secret TUI.

## Prochaines Étapes
Maintenant que le démon est complet (historique, mémoire, sécurité, contrôle local, affichage TUI), la prochaine évolution logique est de l'exposer de manière RESTful via un service HTTP (Passe 51) qui pourra lui-même être attaqué par un frontend externe, de façon bornée.
