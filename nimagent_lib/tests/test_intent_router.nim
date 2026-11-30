import unittest
import ../src/contextual_safety_runtime/router/intent_router

suite "Intent Router (Passe 4A)":
  test "test_debug_prompt_is_debug_code_test":
    let p = routeIntent("corrige ce bug")
    check tkDebug in p.kinds
    check tkCode in p.kinds
    check p.primaryKind == tkDebug
    check p.requiresGitState == true

  test "test_architecture_prompt_is_architecture":
    let p = routeIntent("quelle est l'architecture du module core ?")
    check tkArchitecture in p.kinds
    check p.primaryKind == tkArchitecture

  test "test_translation_prompt_is_translation_raw_only":
    let p = routeIntent("traduis ce fichier en anglais")
    check tkTranslation in p.kinds
    check p.requiresRawForDecision == true

  test "test_unknown_prompt_is_conservative":
    let p = routeIntent("salut comment ça va")
    check tkUnknown in p.kinds
    check p.primaryKind == tkUnknown

  test "test_multilabel_prompt":
    let p = routeIntent("implémente cette feature et corrige les tests et ajoute au readme")
    check tkCode in p.kinds
    check tkTest in p.kinds
    check tkDocs in p.kinds
