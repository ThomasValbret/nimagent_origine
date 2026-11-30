import std/[json, options, strutils, asyncdispatch, tables, times]
import ../../agent
import ../core/context_types
import ../patch/[patch_types, patch_proposal, patch_validator, patch_review, patch_sandbox, sandbox_patch_apply, sandbox_test_runner, promotion_plan]
import ../reflection/[action_types, action_gate, reflection_types]
import ../../tools/registry
import ./contextual_runtime_hooks
import ../router/intent_router
import ../context/context_window

proc installPatchProposalTool*(agent: Agent, state: ContextualRuntimeState, sandboxMode = false) =
  let schema = %*{
    "type": "object",
    "properties": {
      "targetPath": {"type": "string", "description": "Chemin du fichier à patcher"},
      "oldStart": {"type": "string", "description": "Ligne de début du bloc à remplacer"},
      "oldEnd": {"type": "string", "description": "Ligne de fin du bloc à remplacer"},
      "oldContent": {"type": "string", "description": "Ancien contenu exact à remplacer"},
      "newContent": {"type": "string", "description": "Nouveau contenu proposé"},
      "rationale": {"type": "string", "description": "Explication du patch"},
      "evidenceViewIds": {"type": "string", "description": "Liste des IDs de vues (séparés par virgule) justifiant le patch"},
      "expectedTests": {"type": "string", "description": "Liste des chemins de tests (séparés par virgule) pour valider le patch"}
    },
    "required": ["targetPath", "oldStart", "oldEnd", "oldContent", "newContent", "rationale"]
  }

  agent.tools.register(
    Tool(
      name: "ctx_submit_patch_proposal",
      description: "Soumet une proposition de patch structurée. Obligatoire avant toute modification. Fournit un résumé structuré des validations, ActionGate et PatchReview. Aucune modification réelle (Passe 20B).",
      schema: schema,
      action: proc(args: JsonNode): Future[ToolResult] {.async.} =
        if not state.prepared.isSome:
          return ToolResult(status: tsError, data: "Contextual state not prepared.")
          
        let prep = state.prepared.get()
        let profile = routeIntent(state.originalPrompt)
        
        let targetPath = args{"targetPath"}.getStr("")
        let oldStartStr = args{"oldStart"}.getStr("0")
        let oldEndStr = args{"oldEnd"}.getStr("0")
        let oldContent = args{"oldContent"}.getStr("")
        let newContent = args{"newContent"}.getStr("")
        let rationale = args{"rationale"}.getStr("")
        let evidenceStr = args{"evidenceViewIds"}.getStr("")
        let testsStr = args{"expectedTests"}.getStr("")
        
        var oldStart = 0
        var oldEnd = 0
        try:
          oldStart = parseInt(oldStartStr)
          oldEnd = parseInt(oldEndStr)
        except ValueError:
          return ToolResult(status: tsError, data: "oldStart and oldEnd must be valid integers.")
          
        let evidenceIds = if evidenceStr != "": evidenceStr.split(",") else: @[]
        let expectedTests = if testsStr != "": testsStr.split(",") else: @[]
        
        let req = ActionRequest(
          kind: akProposePatch,
          reason: rationale,
          targetPath: targetPath,
          lineRange: some(LineRange(first: oldStart, last: oldEnd)),
          proposedContent: newContent,
          relatedViewIds: evidenceIds
        )
        
        var reflection = Reflection()
        if prep.reflection.isSome: reflection = prep.reflection.get()

        # 1. ActionGate Evaluation
        let gateRes = evaluateAction(req, profile, prep.cw, reflection, state.policy)
        if gateRes.decision == agDeny:
          return ToolResult(status: tsError, data: "ActionGate denied proposal: " & gateRes.message)
          
        # Extract base hash from context to satisfy PatchValidator
        var baseHashes = initTable[string, ContentHash]()
        for v in prep.cw.activeViews():
          if v.kind == cvRaw and v.sourceUri.isSome and v.sourceUri.get() == targetPath:
            if v.provenance.sources.len > 0:
              baseHashes[targetPath] = v.provenance.sources[0].contentHash
        
        # 2. Build PatchProposal
        var proposal = PatchProposal(
          id: "prop_20b_" & $now().toTime().toUnix(),
          targetPaths: @[targetPath],
          baseHashes: baseHashes,
          rationale: rationale,
          hunks: @[PatchHunk(
            targetPath: targetPath,
            oldStart: oldStart,
            oldEnd: oldEnd,
            oldContent: oldContent,
            newContent: newContent,
            evidenceViewIds: evidenceIds,
            reason: rationale
          )],
          relatedTask: state.originalPrompt,
          relatedAction: req,
          evidenceViewIds: evidenceIds,
          expectedTests: expectedTests,
          risks: newSeq[string](),
          createdBy: "LLM_ContextualAgent"
        )
        
        # 3. PatchValidator
        let valRes = validatePatchProposal(proposal, profile, prep.cw, reflection, state.policy)
        if valRes.status != ppsValidated:
          var errMsgs = newSeq[string]()
          for c in valRes.checks:
            if not c.passed: errMsgs.add(c.message)
          return ToolResult(status: tsError, data: "PatchValidator rejected proposal: " & errMsgs.join(" | ") & ". Status: " & $valRes.status)
          
        # 4. PatchReview
        let reviewRes = reviewPatchProposal(proposal, profile, prep.cw, reflection, state.policy)
        let reviewWarnings = if reviewRes.warnings.len > 0: reviewRes.warnings.join("; ") else: "No warnings"
        if reviewRes.decision == prdReject:
          return ToolResult(status: tsError, data: "PatchReview rejected proposal: " & reviewWarnings)
          
        var finalMsg = "✅ PatchProposal successfully submitted and evaluated.\n\n"
        finalMsg &= "--- PIPELINE STATUS ---\n"
        finalMsg &= "1. ActionGate: " & $gateRes.decision & "\n"
        finalMsg &= "2. PatchValidator: " & $valRes.status & "\n"
        finalMsg &= "3. PatchReview: " & $reviewRes.decision & " (Warnings: " & reviewWarnings & ")\n"
        
        if not sandboxMode:
          finalMsg &= "\n--- INVARIANTS PASS 20B ---\n"
          finalMsg &= "No file was modified.\n"
          finalMsg &= "No sandbox was created.\n"
          finalMsg &= "No test was executed.\n"
          finalMsg &= "No promotion was attempted.\n"
          return ToolResult(status: tsSuccess, data: finalMsg)
          
        # 5. PatchSandbox
        var sandbox = initSandbox(state.root)
        finalMsg &= "4. Sandbox: Created at " & sandbox.sandboxPath & "\n"
        
        # 6. ApplyPatchInSandbox
        let applyRes = applyPatchToSandbox(proposal, reviewRes, sandbox)
        finalMsg &= "5. ApplyPatchInSandbox: " & $applyRes.status & "\n"
        if applyRes.status != spasApplied:
          destroySandbox(sandbox)
          return ToolResult(status: tsError, data: finalMsg & "\nError: Patch failed to apply.")
          
        # 7. RunTestsInSandbox
        let testRes = runExpectedTestsInSandbox(sandbox, applyRes, reviewRes.testPlan, state.policy)
        finalMsg &= "6. RunTestsInSandbox: " & $testRes.status & "\n"
        if testRes.error != "":
          finalMsg &= "   Test Error: " & testRes.error & "\n"
          
        # 8. PromotionPlan
        let promPlan = buildPromotionPlan(proposal, reviewRes, applyRes, testRes, state.root, sandbox)
        finalMsg &= "7. PromotionPlan Decision: " & $promPlan.decision & "\n"
        if promPlan.decision == pdReady:
          finalMsg &= "   Status: READY FOR PROMOTION (Promotion is disabled in Passe 20C)\n"
        else:
          finalMsg &= "   Status: PROMOTION BLOCKED (" & $promPlan.decision & ")\n"
          
        finalMsg &= "\n--- INVARIANTS PASS 20C ---\n"
        finalMsg &= "Sandbox tests completed.\n"
        finalMsg &= "Workspace unchanged (promoteSandboxPatch is NEVER called).\n"
        
        # Clean up sandbox in 20C context tool
        destroySandbox(sandbox)
        
        return ToolResult(status: tsSuccess, data: finalMsg)
    )
  )
