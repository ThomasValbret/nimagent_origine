## patch_path_resolver.nim
## =======================
## Normalise les chemins cibles des PatchHunk pour garantir qu'un targetPath
## relatif comme "math.nim" correspond toujours à une cvRaw dont sourceUri
## est absolu (ex: "/tmp/workspace/math.nim").
##
## Règles :
##   - relatif                → absolutePath(workspaceRoot / targetPath)
##   - absolu sous root       → inchangé (normalisé)
##   - absolu hors root       → rejeté (PathResolveError)
##   - path traversal         → rejeté via containsPathTraversal()
##   - chemin interdit        → rejeté via GenericValidator.isForbiddenPath()
##
## Le résultat est une forme canonique stable utilisée dans :
##   - PatchHunk.targetPath (avant soumission)
##   - patch_validator (comparaison sourceUri de cvRaw)
##   - applyPatchToSandbox (vérification de sécurité)

import std/[os, strutils]
import ../../core/security

type
  PathResolveError* = object of ValueError
    ## Levée quand le chemin est rejeté (traversal, hors workspace, interdit).

  ResolvedPath* = object
    ## Résultat de la normalisation.
    absolute*: string       ## Chemin absolu canonique
    relative*: string       ## Chemin relatif par rapport à workspaceRoot
    workspaceRoot*: string  ## Racine utilisée pour la résolution

proc normalizePatchTargetPath*(workspaceRoot: string, targetPath: string): ResolvedPath =
  ## Normalise `targetPath` en un chemin absolu canonique sous `workspaceRoot`.
  ##
  ## Raises `PathResolveError` si :
  ##   - `targetPath` contient un path traversal
  ##   - le chemin résolu est hors de `workspaceRoot`
  ##   - le chemin est dans la liste des chemins système interdits
  ##
  ## Usage :
  ##   let rp = normalizePatchTargetPath("/workspace", "math.nim")
  ##   assert rp.absolute == "/workspace/math.nim"
  ##   assert rp.relative == "math.nim"

  # 1. Rejeter les traversals immédiatement
  if containsPathTraversal(targetPath):
    raise newException(PathResolveError,
      "Path traversal détecté dans targetPath: " & targetPath)

  let absRoot = absolutePath(workspaceRoot)
  let normRoot = normalizedPath(absRoot)

  # 2. Résoudre en absolu
  let candidate =
    if isAbsolute(targetPath):
      normalizedPath(targetPath)
    else:
      normalizedPath(absRoot / targetPath)

  # 3. Vérifier que le chemin résolu est sous workspaceRoot
  let sep = $DirSep
  let isUnderRoot = (candidate == normRoot) or
                    candidate.startsWith(normRoot & sep)
  if not isUnderRoot:
    raise newException(PathResolveError,
      "targetPath résolu hors du workspace: " & candidate &
      " (root=" & normRoot & ")")

  # 4. Vérifier les chemins système interdits
  let gv = initGenericValidator()
  if gv.isForbiddenPath(candidate):
    raise newException(PathResolveError,
      "targetPath interdit par GenericValidator: " & candidate)

  # 5. Calculer le chemin relatif canonique
  let rel = candidate[normRoot.len + 1 .. ^1]   # strip root + separator

  return ResolvedPath(
    absolute: candidate,
    relative: rel,
    workspaceRoot: normRoot
  )

proc resolveHunkTargetPath*(workspaceRoot: string, targetPath: string): string =
  ## Variante retournant directement le chemin absolu canonique.
  ## Lève PathResolveError en cas de violation.
  normalizePatchTargetPath(workspaceRoot, targetPath).absolute

proc rawViewMatchesTarget*(sourceUri: string, resolved: ResolvedPath): bool =
  ## Vérifie si une vue cvRaw (sourceUri absolu ou relatif) correspond au
  ## targetPath résolu.
  ## Accepte :
  ##   - sourceUri absolu identique à resolved.absolute
  ##   - sourceUri relatif identique à resolved.relative
  ##   - sourceUri normalisé == resolved.absolute
  if sourceUri == resolved.absolute:
    return true
  if sourceUri == resolved.relative:
    return true
  try:
    if normalizedPath(sourceUri) == resolved.absolute:
      return true
    if normalizedPath(resolved.workspaceRoot / sourceUri) == resolved.absolute:
      return true
  except:
    discard
  return false
