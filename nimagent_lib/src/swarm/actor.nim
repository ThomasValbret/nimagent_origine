## Module encapsulant les agents classiques pour les transformer en SwarmActors
## capables d'écouter et de publier sur le bus d'événements.
import ../utils/async_compat
import ../agent
import ./bus

type
  SwarmActor* = ref object
    ## Un SwarmActor encapsule un Agent classique pour le connecter au bus d'événements.
    ## Il réagit automatiquement aux messages qui l'intéressent.
    agent*: Agent
    bus*: SwarmBus
    inboxTopics*: seq[string]
    outboxTopic*: string

proc newSwarmActor*(agent: Agent, bus: SwarmBus, inboxTopics: seq[string], outboxTopic: string = ""): SwarmActor =
  ## Crée un acteur autonome.
  ## `inboxTopics` : Les sujets que l'agent écoute.
  ## `outboxTopic` : Le sujet sur lequel l'agent publiera sa réponse finale (optionnel).
  result = SwarmActor(
    agent: agent, 
    bus: bus, 
    inboxTopics: inboxTopics, 
    outboxTopic: outboxTopic
  )

proc start*(actor: SwarmActor) =
  ## Démarre l'acteur en l'abonnant au bus. Dès qu'un message correspondant
  ## à ses `inboxTopics` est publié, son moteur ReAct se lance en tâche de fond.
  for topic in actor.inboxTopics:
    actor.bus.subscribe(topic, proc(msg: SwarmMessage): Future[void] {.async.} =
      # On formate le message pour donner du contexte au LLM
      let prompt = "Nouvelle tâche de [" & msg.sender & "] sur le sujet [" & msg.topic & "]:\n" & msg.content
      
      # L'agent exécute sa boucle de réflexion (ReAct) de manière asynchrone
      let response = await actor.agent.run(prompt)
      
      # S'il a une boîte de sortie configurée, il publie son résultat pour le reste de l'essaim
      if actor.outboxTopic != "":
        actor.bus.publish(actor.outboxTopic, actor.agent.name, response)
    )
