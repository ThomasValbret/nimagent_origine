##
## Module Human-In-The-Loop (HITL) permettant de suspendre l'exécution d'un agent
## pour demander une validation ou une information à l'utilisateur humain via le terminal,
## sans bloquer les autres agents de l'essaim.
##
## Note: Utilise asyncdispatch uniquement car Chronos a des contraintes différentes
## sur les closures async (raises: []) qui sont incompatibles avec le bus d'événements.
##

when not defined(useChronos):
  import ../utils/async_compat
  import std/[tables, strutils]
  import ../utils/json_compat
  import ./bus
  import ../tools/registry

  # Variables locales au thread (Thread variables) pour conserver l'état du HITL
  # Cela permet à l'outil askHuman d'y accéder sans nécessiter de contexte complexe.
  var pendingAsks {.threadvar.}: Table[string, Future[string]]
  var globalBus {.threadvar.}: SwarmBus
  var nextAskId {.threadvar.}: int

  proc initHITL*(bus: SwarmBus) =
    ## Initialise le système Human-In-The-Loop.
    ## Il abonne l'acteur humain au bus d'événements pour intercepter les questions.
    globalBus = bus
    pendingAsks = initTable[string, Future[string]]()

    bus.subscribe("human.ask", proc(msg: SwarmMessage): Future[void] {.async.} =
      echo "\n========================================="
      echo "👨‍💻 [INTERVENTION REQUISE par ", msg.sender, "]"
      echo "Question : ", msg.content
      echo "========================================="
      stdout.write("> Ta réponse : ")
      stdout.flushFile()

      # readLine bloque le terminal localement jusqu'à ce que l'humain valide
      let reponse = stdin.readLine()

      if msg.metadata != nil and msg.metadata.hasKey("id"):
        let id = msg.metadata["id"].getStr()
        if pendingAsks.hasKey(id):
          # La ligne magique : on accomplit la promesse (Future) avec la réponse.
          # Cela va instantanément réveiller l'agent qui était en pause sur `await` !
          pendingAsks[id].complete(reponse)
          pendingAsks.del(id)
    )

  # L'outil LLM que tu pourras donner à tes agents.
  llmTool "Demande une information, une decision ou une validation a l'utilisateur humain.":
    proc askHuman(question: string): Future[string] {.async.} =
      if globalBus == nil:
        return "Erreur système : Aucun humain n'est connecté à l'essaim pour répondre."

      nextAskId += 1
      let id = $nextAskId

      # On crée une promesse asynchrone qui ne sera résolue que quand l'humain aura tapé sa réponse
      let promise = newFuture[string]("human_response_" & id)
      pendingAsks[id] = promise

      # On crie sur le bus qu'on a besoin d'aide !
      globalBus.publish("human.ask", "Agent", question, %*{"id": id})

      # On suspend l'exécution de cet outil (et donc la boucle ReAct de l'agent)
      return await promise

else:
  ## Mode Chronos - Placeholder
  import ../utils/async_compat
  import ../utils/json_compat
  import ./bus
  import ../tools/registry

  # Variables factices pour Chronos
  var pendingAsksDummy {.threadvar.}: int
  var globalBusDummy {.threadvar.}: SwarmBus

  proc initHITL*(bus: SwarmBus) =
    ## Placeholder pour Chronos
    echo "[HITL] Mode Chronos - Human-in-the-loop non implémenté"
    echo "[HITL] Le bus d'événements nécessite une adaptation pour Chronos"
    globalBusDummy = bus

  llmTool "Demande une information (placeholder Chronos).":
    proc askHuman(question: string): Future[string] {.async.} =
      await sleepAsync(100.milliseconds)
      return "[HITL] Mode Chronos - Fonctionnalité non disponible"
