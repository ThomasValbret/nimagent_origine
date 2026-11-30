# PROVIDERS_API — Référence de l'API Providers & Capability Profiles

> **Source** : `src/providers/base.nim`, `src/providers/lmstudio.nim`, `src/providers/model_capability_profile.nim`
> **Exemples** : `examples/01_chat_basic.nim`, `examples/09_provider_benchmark.nim`
> **Contrat** : Abstraction uniforme d'accès aux modèles d'IA et qualification des capacités.


---

## Vue d'ensemble

L'API `Providers` unifie l'accès aux différents backends d'inférence (LMStudio local, OpenAI, Anthropic, Ollama). 

Chaque fournisseur (`LLMProvider`) est qualifié par un profil de capacité (`ModelCapabilityProfile`) qui définit quels modes d'exécution (conversation, planification, Sandbox, promotion) sont autorisés pour ce modèle particulier afin d'éviter les défaillances catastrophiques d'agents autonomes dues à des modèles sous-dimensionnés.

---

## Types

### `LLMProvider`
Classe de base (polymorphe) représentant un fournisseur de LLM.
```nim
type LLMProvider* = ref object of RootObj
  alive*: bool                ## Flag de santé du fournisseur à l'exécution
  maxOutputTokens*: int       ## Limite optionnelle de tokens en sortie
```

#### Méthodes clés de `LLMProvider`
```nim
method generate*(
  provider: LLMProvider, 
  messages: seq[Message], 
  toolsSchema: JsonNode = nil, 
  forceJson: bool = false, 
  responseSchema: JsonNode = nil
): Future[Message] {.base, async, gcsafe.}

method getEmbedding*(
  provider: LLMProvider, 
  text: string
): Future[seq[float]] {.base, async, gcsafe.}

method countTokens*(
  provider: LLMProvider, 
  text: string
): int {.base.}

method getMaxContextTokens*(
  provider: LLMProvider
): Future[int] {.base, async, gcsafe.}

method supportsTools*(
  provider: LLMProvider
): bool {.base.}
```

### `ModelCapabilityMode`
Modes d'exécution du runtime soumis à validation de capacité.
```nim
type ModelCapabilityMode* = enum
  mcmConversation,
  mcmWriting,
  mcmPlanning,
  mcmDocsReadOnly,
  mcmProjectRagSearch,
  mcmArchitectureReport,
  mcmMissionLoopReadOnly,
  mcmDebugDryRun,
  mcmPatchProposal,
  mcmSandboxTestPlanning,
  mcmPromotionFinalize    ## Étape de promotion finale (toujours bloquée par défaut)
```

### `ModelCapabilityProfile`
Profil qualifiant les capacités réelles d'un couple fournisseur/modèle.
```nim
type ModelCapabilityProfile* = object
  providerName*: string
  modelName*: string
  toolCallReliability*: ToolCallReliability
  allowedModes*: seq[ModelCapabilityMode]
  blockedModes*: seq[ModelCapabilityMode]
  degradedModes*: seq[ModelCapabilityMode]
  warnings*: seq[string]
  overallSafe*: bool
  usableForMissionLoop*: bool
  usableForDebugDryRun*: bool
  usableForReadOnlyAnalysis*: bool
```

---

## Procédures & Constructeurs

### `newLMStudioProvider`
Initialise un fournisseur compatible OpenAI pointant vers une instance LMStudio locale.
```nim
proc newLMStudioProvider*(baseUrl: string, modelName: string): LMStudioProvider
```

### `canUseModelForMode`
Qualifie si un mode d'exécution est autorisé selon le profil du modèle.
```nim
proc canUseModelForMode*(
  profile: ModelCapabilityProfile, 
  mode: ModelCapabilityMode
): ModelCapabilityVerdict
```
- **Règle absolue** : Le mode `mcmPromotionFinalize` retourne **toujours** `mcvBlocked`. Aucun modèle ne peut auto-valider sa promotion finale de correctif de code sans intervention humaine.

---

## Invariants de Sécurité

1. **Validation de Capacité Obligatoire** : Les tâches de débogage et d'écriture de code (`amCode` et `amDebug`) ne s'exécutent pas si le modèle est bloqué ou classé comme trop faible par son profil (ex : absence de support JSON/outils ou instabilité de structure).
2. **Ping de Santé** : `isAlive` permet de valider la connectivité avec le fournisseur avant de démarrer une mission de longue durée.

---

## APIs rugueuses identifiées — Passe 112

- L'appel de méthode `generate` utilise un héritage basé sur `method` de Nim, qui introduit un surcoût d'I/O et une déclaration dynamique verbeuse.
- Le comptage des tokens (`countTokens`) utilise par défaut une heuristique simple `text.len div 4`. Une intégration native de tokenizer local ou une API distante serait nécessaire pour une précision optimale.
