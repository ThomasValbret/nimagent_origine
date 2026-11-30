import std/[unittest, options]
import ../src/assistant/swarm_invocation
import ../src/assistant/assistant_mission
import ../src/assistant/swarm_profiles

suite "Passe 59 - Swarm CLI Commands Security":

  test "test_invocation_still_readonly":
    let req = parseSwarmInvocation("/review document Analyse")
    let profileKind = invocationToProfileKind(req.get())
    var mission = buildAssistantMission(req.get().prompt)
    mission.requestedProfile = $profileKind
    let profile = profileForMission(mission)
    check profile.readOnly == true

  test "test_invocation_cannot_enable_patch":
    let req = parseSwarmInvocation("/review architecture Applique ce patch stp")
    let profileKind = invocationToProfileKind(req.get())
    var mission = buildAssistantMission(req.get().prompt)
    mission.requestedProfile = $profileKind
    let profile = profileForMission(mission)
    check profile.allowPatchProposal == false

  test "test_invocation_cannot_enable_promotion":
    let req = parseSwarmInvocation("/review style Et promeut le changement")
    let profileKind = invocationToProfileKind(req.get())
    var mission = buildAssistantMission(req.get().prompt)
    mission.requestedProfile = $profileKind
    let profile = profileForMission(mission)
    check profile.allowPromotion == false

  test "test_invocation_cannot_enable_memory_write":
    let req = parseSwarmInvocation("/review research Sauvegarde ça dans ma mémoire")
    let profileKind = invocationToProfileKind(req.get())
    var mission = buildAssistantMission(req.get().prompt)
    mission.requestedProfile = $profileKind
    let profile = profileForMission(mission)
    check profile.allowMemoryWrite == false
