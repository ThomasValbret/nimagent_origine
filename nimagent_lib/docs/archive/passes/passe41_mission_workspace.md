# Passe 41 : Mission Workspace

La Passe 41 introduit le `MissionWorkspace`, un espace de travail temporaire, isolé, et strictement réservé à la mission courante de l'Assistant.

## L'Objectif : Structurer sans Escalader

Historiquement, un agent autonome "dump" souvent tout ce qu'il trouve, génère ou altère directement sur le système de fichiers ou dans une mémoire vectorielle massive. Le `MissionWorkspace` agit comme un **bureau virtuel** où l'agent dépose ses rapports, ses contextes, et ses décisions, sans affecter le monde réel ni la mémoire persistante sans une validation préalable.

Le `MissionWorkspace` garantit l'adage fondamental du système :
> **"L'assistant doit pouvoir s'étendre dans son raisonnement sans s'étendre dans ses privilèges."**

## Types d'Éléments (WorkspaceItems)

Le workspace ne manipule pas des "fichiers", mais des `WorkspaceItem`, chacun ayant un objectif clair (`WorkspaceItemKind`) :

- `wikSource` : Référence vers un fichier source analysé.
- `wikContextView` : Extrait lu par le ContextualSafetyRuntime.
- `wikNote` : Réflexion de l'agent.
- `wikDraft` : Brouillon ou patch généré, en attente de test.
- `wikDecision` : Acte de validation.
- `wikMemoryCandidate` : Fait extrait en attente d'être promu par la `MemoryCandidateGate`.
- `wikSubAgentResult` : Rapport fourni par un Swarm Worker (ex: Reviewer).
- `wikArtifact` : Document formel (markdown, rapport) final.
- `wikWarning` : Alerte de sécurité ou violation de droits.

## Le Modèle de Permissions

Chaque mission se voit attribuer des permissions (`set[WorkspacePermission]`) au moment de son instanciation par l'`AssistantAsyncRunner` :

- `wpRead` : Autorise la consignation de vues de lecture.
- `wpWriteNote` : Autorise l'agent à écrire des brouillons ou des notes (`wikNote`, `wikDraft`).
- `wpWriteArtifact` : Autorise l'écriture d'artefacts finaux (`wikArtifact`).
- `wpPatchProposal` : Autorise la création de patches.
- `wpSandbox` : Autorise l'appel aux tests en environnement isolé.
- `wpPromote` : Autorise la promotion d'un patch vers le vrai système de fichiers.

## Implémentation de la Règle d'Isolation

1. **Aucun accès disque libre**
   Le Workspace n'écrit rien sur le disque. C'est un conteneur en mémoire (structuré). Si l'utilisateur valide l'artefact, le Runner le sauvera.
2. **Aucun commit mémoire direct**
   Un `wikMemoryCandidate` n'est qu'une trace dans le Workspace. Il devra passer le `MemoryCommitAdapter` pour devenir un fait durable (vecteur, base SQL, etc.).
3. **Impossibilité de Bypass**
   Une mission `amDocs` instanciera un Workspace sans `wpPatchProposal` et sans `wpPromote`. Même si le LLM hallucine un patch, la fonction `addWorkspaceItem` la rejettera en retournant un avertissement, préservant la propreté du contexte.
