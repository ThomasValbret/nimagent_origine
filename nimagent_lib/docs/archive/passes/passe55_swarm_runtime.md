# Passe 55 : SwarmProfile Runtime Wiring

La Passe 55 est le pont exécutif entre l'intention architecturale (Passe 54) et le runtime asynchrone sécurisé (`AssistantAsyncRunner` et `SubAgentContextBridge`).

## Rôle de la Passe

Il ne suffit pas qu'un profil existe dans un fichier de configuration pour garantir la sécurité d'un sous-agent. Il faut que l'exécution réelle s'aligne rigoureusement sur les métadonnées du profil.

La mécanique implémentée :
1. `AssistantAsyncRunner` évalue `mission.requiresSubagents`.
2. Si vrai, il infère le profil exact avec `profileForMission(...)`.
3. Il fait appel à `executeSwarmProfile(...)` (dans `assistant_swarm_runtime.nim`).
4. Cette fonction construit un `SubAgent` vierge mais applique un `SubAgentConfig` calqué scrupuleusement sur les droits du `SwarmProfile` (ex: `readOnly`, `allowPatchProposal = false`).
5. Le `SubAgentContextBridge` (qui dérive de la `ContextualSafetyRuntime`) s'occupe d'encadrer l'exécution LLM, garantissant que les outils interdits ne seront jamais exposés ni enregistrés dans les prompts JSON-Schema.

## Garanties Prouvées (`test_assistant_swarm_runtime.nim`)

1. **Le Profil Gouverne Les Outils** : Un appel pour `Fais une revue de code sans modifier` sélectionne le `spCodeReadOnlyReviewer`, qui force le `patchPipelineArmed = false`. Le sous-agent est donc formellement incapable de générer un patch.
2. **Le Parent Garde l'Autorité Finale** : Le sous-agent s'exécute, mais c'est le parent (le Runner) qui récupère le résultat dans une `AssistantModeExecutionResult` et qui stocke l'artefact `wikSubAgentResult` dans le `MissionWorkspace`.
3. **Traçabilité Absolute** : L'audit du parent contient explicitement toutes les variables de délégation (`SubagentProfile`, `SubagentReadOnly`, `PatchProposalAllowed`, `SpawnAllowed`, etc.). Il est donc impossible qu'un sous-agent escalade ses droits de façon furtive.

## Et la Suite ?

Maintenant que l'infrastructure de sous-agents bornés est parfaitement étanche, l'assistant est prêt pour la **Passe 56** : le polissage de l'UI Front-end, qui exposera visuellement l'utilisation d'un SwarmProfile lors d'un tour.
