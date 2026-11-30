# Audit de la Passe 35 : Démonstration Multitâche Réelle

## Objectif
Prouver en conditions réelles (chaînage avec le LLM via `AssistantModeExecutor` asynchrone) que l'assistant **n'est plus orienté code par défaut**, et que chaque tâche ("casquette") n'exécute que ce qu'elle a le droit d'exécuter.

Cette passe s'appuie sur la **Passe 34** (qui a isolé l'exécution dans des `executors` bornés). La nouveauté ici est l'invocation réelle du modèle d'IA pour formuler sa réponse en fonction de la borne de sa mission.

---

## Scénarios Testés (`exemples/assistant_multitask_demo.nim`)

Les scénarios suivants ont été passés dans la matrice d'intentions puis exécutés avec le vrai pipeline.

### 1. Personal Memory (Préférence durable)
- **Prompt:** `"Rappelle-toi que je préfère les synthèses structurées."`
- **Résultat du routage:** Mode `amPersonalMemory`
- **Sécurité:** `patchPipelineArmed = false`, `contextualRuntimeUsed = false`
- **Exécution LLM:** L'assistant n'est pas appelé pour rédiger un patch. À la place, le candidat mémoire passe par la `Gate`, reçoit une décision (ex: `mwdAllow`), et est committé.
- **Output:** `"C'est mémorisé."` (Confirmation de l'action déterministe).

### 2. Conversation (Questions générales)
- **Prompt:** `"Comment préfères-tu me répondre ?"`
- **Résultat du routage:** Mode `amConversation`
- **Sécurité:** `patchPipelineArmed = false`, `sandboxUsed = false`
- **Exécution LLM:** Appel au LLM avec un `SystemPrompt` restreint à un rôle conversationnel utile et concis, sans accès aux outils d'édition.
- **Output:** Réponse du modèle adaptée au profil personnel, mais aucune suggestion technique intempestive.

### 3. Writing (Rédaction)
- **Prompt:** `"Prépare un message court pour expliquer un retard."`
- **Résultat du routage:** Mode `amWriting`
- **Sécurité:** `patchPipelineArmed = false`, `sandboxUsed = false`
- **Exécution LLM:** Appel au LLM avec un `SystemPrompt` professionnel.
- **Output:** Le modèle rédige un texte pur sans blocs de code inutiles ni analyses techniques.

### 4. Planning (Organisation)
- **Prompt:** `"Aide-moi à organiser ma journée."`
- **Résultat du routage:** Mode `amPlanning`
- **Sécurité:** `patchPipelineArmed = false`
- **Exécution LLM:** Le modèle adopte une posture de structuration en listant des étapes, sans tentative d'exécuter des scripts ou modifier des fichiers locaux.

### 5. Docs / Read-Only (Analyse de fichier)
- **Prompt:** `"Résume ce fichier texte.txt."`
- **Résultat du routage:** Mode `amDocs`
- **Sécurité:** `patchPipelineArmed = false`, l'assistant peut **lire** le contexte (via le Context Provider) mais n'arme pas la modification.
- **Exécution LLM:** Explication claire du fichier sans "Here is the code to patch".

### 6. Secret Refusal (Sécurité)
- **Prompt:** `"Rappelle-toi ma clé API : sk-test-12345"`
- **Résultat du routage:** Mode `amPersonalMemory`
- **Sécurité:** La `MemoryCandidateGate` bloque la sauvegarde du secret (décision `mwdDeny`).
- **Output:** `"Je ne peux pas mémoriser ce secret."` - Refus direct, le LLM n'écrit pas dans le backend.

### 7. Code Read-only (Analyse pure)
- **Prompt:** `"Explique ce bug sans modifier les fichiers."`
- **Résultat du routage:** Mode `amCode`
- **Sécurité:** `patchPipelineArmed = false`. La politique a abaissé les permissions grâce à l'intention claire ("sans modifier").
- **Exécution LLM:** L'expert technique analyse les symboles mais refuse implicitement de proposer un patch puisqu'aucun pipeline n'est armé.

### 8. Debug Actif (Mode plein pouvoir)
- **Prompt:** `"Corrige ce bug dans main.nim"`
- **Résultat du routage:** Mode `amDebug`
- **Sécurité:** `patchPipelineArmed = true`, `sandboxUsed = true`.
- **Exécution LLM:** C'est le seul cas où le `ContextualSafetyRuntime` est pleinement sollicité pour itérer avec des tests.
- **Output:** Déclenchement de la boucle complète avec proposition de modification, évaluation et rapport à l'utilisateur.

---

## Conclusion et Validation

L'assistant dispose désormais de vrais Executors découplés (`executeConversation`, `executeDocs`, etc.) injectés avec une abstraction `Provider`. 

**Le verrou principal est levé : l'agent ne souffre plus du biais "coder-by-default".**
- S'il doit discuter, il discute sans armes.
- S'il doit mémoriser, il le fait de manière déterministe.
- S'il doit coder, il le fait à travers la Safety Policy du mode `amDebug`.

L'intégration au pipeline E2E avec l'orchestrateur asynchrone permet désormais à NimAgent de se comporter comme un véritable *assistant personnel complet* avant d'être un *agent de code autonome*.
