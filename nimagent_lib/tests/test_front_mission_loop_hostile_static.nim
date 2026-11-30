import std/[unittest, strutils, os]

suite "Passe 87 - Frontend MissionLoop Hostile Static Analysis":
  setup:
    let appJs = readFile("web/app.js")
    let indexHtml = readFile("web/index.html")

  test "test_front_loop_has_no_execute_all_or_auto_approve":
    # Le frontend ne doit jamais inclure ces flags dangereux dans son JS, même commentés !
    check not appJs.contains("allowPromotion")
    check not appJs.contains("executeAll")
    check not appJs.contains("autoApprove")

  test "test_front_loop_has_no_hostile_endpoints":
    # Le frontend doit s'abstenir de taper directement sur des endpoints arbitraires non autorisés
    check not appJs.contains("/promote")
    check not appJs.contains("/applyPatch")
    check not appJs.contains("/runCommand")
    
  test "test_front_loop_controls_are_safe":
    # Vérifier que le bouton et les limites sont configurés correctement
    check indexHtml.contains("max=\"15\"")
    check indexHtml.contains("btn-run-mission-loop")
