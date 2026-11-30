# EXAMPLES_GAPS — Écarts entre l'API Naturelle et l'API Réelle

Ce document analyse les écarts entre les APIs "naturelles" que l'on pourrait imaginer en tant qu'utilisateur de bibliothèque, et les signatures réelles que nous avons dû implémenter et utiliser pour faire compiler les exemples de code `ex01` à `ex09`.

---

## Tableau de Comparaison des Écarts

| Composant | API Imaginée / Souhaitable | API Réelle (Passe 111) | Impact / Pourquoi cet écart ? |
|-----------|----------------------------|------------------------|-------------------------------|
| **ProjectWorkspace** | `initWorkspace(path)` | `initProjectWorkspace(sessionId, rootPath)` | `sessionId` est structurellement requis par l'infrastructure pour l'isolation multi-utilisateurs. |
| **ProjectWorkspace** | `let files = workspace.files` (déjà scannés) | `status = pwsNeedsScan` après init | Le scan physique des fichiers est différé par soucis de performance sur les grands dépôts. |
| **RAG Search** | `results = search(query)` | `searchRagIndex(index, workspace, query)` | L'index et le workspace sont découplés, nécessitant de passer l'index modifiable (`var`) pour mettre à jour la fraîcheur (`stale`). |
| **RAG Search** | `res.snippet` / `res.filePath` | `res.preview` / `res.relativePath` | Le système de sandbox exige que seuls les chemins relatifs soient exposés à l'agent. Le terme `preview` évite la confusion avec un fragment arbitraire. |
| **Architecture Report** | `generateReport(workspace)` | `generateArchitectureReport(workspace, deps)` | Le rapport nécessite l'objet global `AssistantExecutionDeps` contenant le LLM Provider et le profil de capacité. |
| **Sandbox application** | `applyPatch(sandbox, hunk)` | `applyPatchToSandbox(proposal, review, sandbox)` | L'application exige un objet `PatchReviewResult` avec une décision `prdAcceptForProposal` validée en amont. |
| **Mission Loop** | `req = requestApproval(action)` | `req = createApprovalRequest(plan, stepId, kind, rationale)` | La requête doit être reliée à une étape spécifique d'un `MissionPlan` existant pour l'observabilité. |

---

## Conclusion et Plan de Transition (Passe 112)

Les exemples `ex01` à `ex09` compilent parfaitement à la fin de la Passe 110/111, mais ils révèlent que l'intégration du SDK exige des connaissances approfondies des structures internes (ex: `AssistantExecutionDeps`, `PatchReviewResult`).

Dans la Passe 112, nous allons introduire une **façade de haut niveau** (`nimagent/facade.nim` ou équivalent) qui encapsulera ces objets de sécurité complexes et offrira des signatures se rapprochant au plus près de la colonne "API Imaginée / Souhaitable", tout en préservant les invariants de sécurité intrinsèques au runtime sous le capot.
