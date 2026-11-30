# Architecture de NimAgent

Le framework `nimagent_lib` est structuré en plusieurs couches isolées afin de garantir la prédictibilité, l'observabilité et la sécurité de l'exécution.

```mermaid
graph TD
    UserCode[Code Utilisateur] -->|import nimagent| PublicFacade[Façade Publique]
    PublicFacade --> AssistantLayer[Couche Assistant / MissionLoop]
    PublicFacade --> project_workspace[Gestion du Workspace]
    PublicFacade --> providers[Gestionnaires de Modèles / LLM]
    AssistantLayer --> contextual_safety[Runtime de Sécurité Contextuelle]
    contextual_safety --> final_promotion[Portail de Promotion Sandbox]
```

## 1. Couche Façade API Publique (Passe 112)
La façade publique stable réexporte de manière sélective uniquement les capacités sécurisées (« read-only par défaut »). Elle masque les pointeurs internes mutables et bloque toute tentative de contournement des grilles d'autorisation.
- **Entrée unique** : `import nimagent`
- **Garanties** : Aucun accès direct aux routines de modification (`promote`), pas de shell brut public, pas d'exécution concurrente non contrôlée.

## 2. Couche Assistant & Orchestration (BETA / RC)
L'orchestrateur principal gère le cycle de vie de la `MissionLoop`. Il convertit l'objectif de l'utilisateur en plan de mission declaratif (`MissionPlan`) et coordonne la mémoire contextuelle.

## 3. Gestion de l'Espace de Travail (Project Workspace)
Une abstraction rigide et cloisonnée entre l'agent et le système de fichiers réel, gouvernée par `ProjectWorkspacePolicy`. Elle bloque les traversées de chemins (`../`) et interdit la lecture de secrets (tels que `.env` ou `.git`).

## 4. Fournisseurs de Modèles (Providers)
Interface uniforme supportant l'inférence locale (Ollama, LMStudio, Llama.cpp) et cloud (OpenAI, Gemini, Anthropic). Le module intègre le `ModelSuitabilityGate` pour vérifier la conformité du modèle vis-à-vis des exigences de la mission.

## 5. Tâches secondaires (Background Jobs - BETA)
Permet l'exécution asynchrone hors du thread principal de tâches de maintenance et d'indexation (scan de fichiers, indexation RAG, rapport architectural), limitées à 50 tâches actives pour éviter l'épuisement des ressources.

## Contrôles d'Intégrité (Invariants)
Tous les contrôles de conformité du workspace s'appuient sur un double hachage cryptographique (`secureHash` / `ContentHash`), interdisant l'usage du hachage natif non sécurisé de Nim.
