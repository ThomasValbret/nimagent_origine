import std/[unittest, json, asyncdispatch, tables, sets, net]
import ../src/cognitive_harness/m8_consensus
import ../src/reflexive/harness_types

suite "Passe M8 - Swarm Transport & Consensus":

  test "test_m8_simulated_mode_by_default":
    # 1. Vérifier que par défaut le mode est tmSimulated
    let coord = initSwarmCoordinator("agent_default")
    check coord.transportMode == tmSimulated
    check coord.running == false
    
    # 2. Proposer une politique en mode simulé
    let config = %*{"param": 123}
    let propId = coord.proposePolicy("simulated_policy", ptThink, config)
    
    # La proposition doit être stockée localement
    check propId in coord.proposals
    let prop = coord.proposals[propId]
    check prop.state == csVoting
    check prop.proposer == coord.agent_id

  test "test_m8_integration_network_consensus_secure":
    # 1. Initialiser 3 coordinateurs locaux avec mot de passe valide
    let coordA = initSwarmCoordinator("agent_a")
    let coordB = initSwarmCoordinator("agent_b")
    let coordC = initSwarmCoordinator("agent_c")
    
    let password = "my_secure_swarm_password"
    let discoveryPort = Port(10022)
    
    # Démarrer le transport local par défaut (127.0.0.1) avec le password partagé
    # Cela va faire passer leur mode à tmSockets
    coordA.startTransport(Port(0), discoveryPort, "127.0.0.1", "127.0.0.1", password)
    coordB.startTransport(Port(0), discoveryPort, "127.0.0.1", "127.0.0.1", password)
    coordC.startTransport(Port(0), discoveryPort, "127.0.0.1", "127.0.0.1", password)
    
    check coordA.transportMode == tmSockets
    check coordB.transportMode == tmSockets
    check coordC.transportMode == tmSockets
    
    check coordA.running == true
    check coordB.running == true
    check coordC.running == true
    
    # Laisser tourner la boucle asynchrone pour l'auto-découverte locale
    for i in 0 .. 15:
      poll(100)
    
    # Secours manuel si le broadcast UDP est désactivé/filtré par l'hôte
    if coordA.peers.len < 2:
      discard waitFor coordA.connectToPeer(coordB.agent_id, "127.0.0.1", coordB.listenPort)
      discard waitFor coordA.connectToPeer(coordC.agent_id, "127.0.0.1", coordC.listenPort)
      discard waitFor coordB.connectToPeer(coordC.agent_id, "127.0.0.1", coordC.listenPort)
      
      for i in 0 .. 5:
        poll(100)
        
    # 4. Proposer une politique depuis l'agent A
    let config = %*{"redundancy": 3, "learning_rate": 0.01}
    let propId = coordA.proposePolicy("consensus_policy", ptObserve, config)
    
    # Laisser tourner la boucle d'événements pour propager la proposition chiffrée/signée
    for i in 0 .. 15:
      poll(100)
      
    # 5. Vérifier que la proposition a bien été déchiffrée, signée et acceptée par consensus
    check propId in coordA.proposals
    let proposalA = coordA.proposals[propId]
    check proposalA.state == csAccepted
    
    # 6. Arrêter proprement le transport (doit repasser en tmSimulated)
    coordA.stopTransport()
    coordB.stopTransport()
    coordC.stopTransport()
    
    check coordA.transportMode == tmSimulated
    check coordB.transportMode == tmSimulated
    check coordC.transportMode == tmSimulated

  test "test_m8_tampered_password_ignored":
    # Vérifier qu'un agent avec un mauvais mot de passe voit ses messages rejetés (signature invalide)
    let coordA = initSwarmCoordinator("agent_a")
    let coordHostile = initSwarmCoordinator("agent_hostile")
    
    let discoveryPort = Port(10023)
    
    # Agent A utilise "secret_pass", l'agent Hostile utilise "bad_pass"
    coordA.startTransport(Port(0), discoveryPort, "127.0.0.1", "127.0.0.1", "secret_pass")
    coordHostile.startTransport(Port(0), discoveryPort, "127.0.0.1", "127.0.0.1", "bad_pass")
    
    # Connexion manuelle
    let sock = waitFor coordHostile.connectToPeer(coordA.agent_id, "127.0.0.1", coordA.listenPort)
    check sock != nil
    
    # Hostile envoie une proposition avec sa propre clé
    let config = %*{"hostile": true}
    let propId = coordHostile.proposePolicy("hostile_policy", ptAct, config)
    
    # Laisser tourner la boucle
    for i in 0 .. 5:
      poll(100)
      
    # Agent A ne doit pas avoir enregistré la proposition car la signature spécifique a échoué
    check propId notin coordA.proposals
    
    coordA.stopTransport()
    coordHostile.stopTransport()
