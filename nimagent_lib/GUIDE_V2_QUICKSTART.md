# NimAgent SDK - Guide V2 (Quickstart)

Bienvenue dans l'architecture NimAgent V2. L'objectif de cette version est de garantir une **Developer Experience (DX) absolue**. Fini le code "verbeux", la gestion de la mémoire, ou la boucle de terminal manuelle. Tout est intégré dans les caractéristiques natives de l'Agent.

## 1. Création de l'Agent Minimaliste

Le SDK est capable de gérer automatiquement l'instanciation, la sauvegarde/restauration de la mémoire et l'interface du terminal en seulement quelques lignes.

```nim
import agent
import config
import providers/llamacpp
import utils/async_compat

proc main() {.async.} =
  # 1. Le Cortex (Moteur local, OpenAI, etc.)
  let moteur = newLlamaCppProvider(
    baseUrl = "http://localhost:8082", 
    model = "qwen2.5-7B-Instruct.gguf"
  )
  
  # 2. L'Agent
  # autoSave = true : Charge automatiquement "<nom>_memory.json" au démarrage,
  # et sauvegarde automatiquement à la fin de chaque réflexion de l'agent.
  let eve = newAgent("eve", provider = moteur, autoSave = true)
  
  # 3. Le Terminal (REPL)
  # Lance une boucle de chat automatique dans la console.
  await eve.chatLoop()

when isMainModule:
  waitFor main()
```

## 2. Configuration Avancée

Si vous avez besoin de changer l'emplacement de sauvegarde ou la taille du contexte avant d'activer l'`autoSave`, modifiez simplement la configuration avant la création :

```nim
var cfg = defaultConfig()
cfg.autoSavePath = "dossiers/secrets/cerveau_profond.json"
cfg.maxContextTokens = 32000 # Mettre à 0 pour laisser l'agent interroger le modèle.

let eve = newAgent("eve", provider = moteur, autoSave = true, config = cfg)
```

## 3. Les Outils (Tools / Skills)

NimAgent V2 possède un système de macro très puissant. Vous n'avez pas à écrire de schémas JSON pour vos outils.
Annôtez n'importe quelle fonction Nim classique avec le pragma `{.llmTool: "Description".}`, et le compilateur Nim générera le JSON Schema complet et sécurisé, ainsi qu'une fonction `[NomDeLaFonction]Tool()` prête à être enregistrée.

```nim
import std/times

# 1. On déclare la fonction avec le pragma llmTool
proc quelleHeureEstIl(): string {.llmTool: "Retourne l'heure et la date actuelle du système.".} =
  return $now()

proc main() {.async.} =
  let moteur = newLlamaCppProvider(...)
  
  # 2. On crée le registre d'outils
  let mesOutils = newToolRegistry()
  
  # 3. On enregistre l'outil généré par la macro (en ajoutant 'Tool' à la fin du nom)
  mesOutils.register(quelleHeureEstIlTool())
  
  # 4. On donne le registre à la naissance
  let eve = newAgent("eve", provider = moteur, autoSave = true, tools = mesOutils)
  
  await eve.chatLoop()
```
