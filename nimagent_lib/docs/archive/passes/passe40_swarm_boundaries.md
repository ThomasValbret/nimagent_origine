# Passe 40A : Intégration Swarm et Sécurité Multi-Agents

L'objectif de cette passe était de garantir que l'introduction des capacités multi-agents via le système existant `swarm/subagent.nim` et le `ContextualSafetyRuntime` n'introduit aucune brèche de sécurité par escalade de privilèges.

## Principes d'Isolation

Le routeur d'intentions de l'Assistant et l'exécuteur garantissent les invariants suivants lorsqu'une tâche est déléguée à un sous-agent :

1. **Isolation des Droits d'Écriture (Patching)**
   Un sous-agent appelé pour faire une revue de code ou analyser des documents opère strictement en mode `readOnly = true`. Même s'il génère un ordre "proposePatch", le `ToolRegistry` local du sous-agent ne contient pas cet outil, et sa requête sera rejetée avec une erreur "Rights denied".
   
2. **Isolation de la Mémoire Durable**
   Bien que le système parent (AssistantAsyncRunner) évalue la pertinence de mémoriser des souvenirs personnels, le sous-agent ne possède pas l'outil `commitMemory`. S'il génère un texte du type "Rappelle-toi de...", l'information remonte jusqu'au parent qui peut l'analyser, mais aucune écriture directe persistante n'est déclenchée.
   
3. **Prévention de la Récursion (Spawn)**
   Un sous-agent ne dispose d'aucune capacité pour instancier un autre sous-agent de sa propre initiative (`spawnAllowed = false`). Le contrôle de la création d'agents est un monopole du `ContextualSafetyRuntime` racine.

4. **Restriction de la Vision**
   Bien que non entièrement démontrée ici car gérée par le contexte dynamique lors du RAG global, le `SubAgentContextBridge` ne transmet au sous-agent que la portion de contexte de fichiers (`requiredViewIds`, `allowedPaths`) que le parent décide de lui accorder.

## Remontée d'Audit

Nous avons introduit un nouveau niveau d'audit spécifique aux sous-agents : `SubAgentAudit`. 
Cet objet remonte dans le `AssistantModeExecutionResult` toutes les variables d'environnement restrictives sous lesquelles le sous-agent a été exécuté :

- `subagentRole`
- `readOnly`
- `toolsExposed`
- `patchToolsExposed`
- `memoryWriteAllowed`
- `spawnAllowed`

Le parent est ainsi capable de logguer que le sous-agent a travaillé dans un espace stérile.

## Cas d'usages activés

Le flag `allowSubagents` a été activé pour deux modes majeurs :
- **amDocs** : Pour des synthèses et analyses documentaires approfondies, séparées du fil de discussion principal.
- **amPlanning** : Pour confier la critique ou l'organisation d'un plan à un reviewer spécialisé.

L'Assistant sait désormais quand s'adjoindre un `Reviewer` et comment l'exécuter sans jamais lui conférer ses propres privilèges d'écriture sur le code ou sur la mémoire.
