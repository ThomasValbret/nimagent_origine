## Module Event Bus implémentant un système Pub/Sub asynchrone pour la communication
## découplée entre plusieurs agents dans une architecture Swarm.
import ../utils/async_compat
import std/[tables, json, sequtils]
type
  SwarmMessage* = object
    topic*: string       # Ex: "task.research", "data.found", "error"
    sender*: string      # Nom de l'agent ou du système qui envoie
    content*: string     # Le contenu principal du message (ex: prompt, résultat)
    metadata*: JsonNode  # Données structurées additionnelles (optionnel)

  MessageHandler* = proc(msg: SwarmMessage): Future[void] {.closure.}

  SwarmBus* = ref object
    ## Le Bus d'Événements centralise la communication entre les agents.
    ## Il permet un découplage total : les agents publient et s'abonnent sans se connaître.
    subs: Table[string, seq[MessageHandler]]

proc newSwarmBus*(): SwarmBus =
  ## Initialise un nouveau bus d'événements.
  SwarmBus(subs: initTable[string, seq[MessageHandler]]())

proc subscribe*(bus: SwarmBus, topic: string, handler: MessageHandler) =
  ## Abonne un agent (via son handler) à un topic spécifique.
  if not bus.subs.hasKey(topic):
    bus.subs[topic] = @[]
  bus.subs[topic].add(handler)

proc unsubscribe*(bus: SwarmBus, topic: string, handler: MessageHandler) =
  ## Remove a handler from a topic subscription.
  if bus.subs.hasKey(topic):
    bus.subs[topic] = bus.subs[topic].filterIt(it != handler)

proc publish*(bus: SwarmBus, topic: string, sender: string, content: string, metadata: JsonNode = newJNull()) =
  ## Publie un message sur le bus. 
  ## L'envoi est "fire-and-forget" : il ne bloque pas l'agent qui publie.
  let msg = SwarmMessage(topic: topic, sender: sender, content: content, metadata: metadata)
  
  if bus.subs.hasKey(topic):
    for handler in bus.subs[topic]:
      # asyncCheck permet d'exécuter la fonction asynchrone en tâche de fond
      # et capture automatiquement toute exception qui pourrait s'y produire.
      try:
        asyncCheck handler(msg)
      except CatchableError:
        discard  # Handler errors must not break the publisher
