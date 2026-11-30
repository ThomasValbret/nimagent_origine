
import std/[json, strutils]

type
  UncertaintyLevel* = object
    cause*: float    # Incertitude sur la racine du problème
    patch*: float    # Incertitude sur la correction
    scope*: float    # Incertitude sur les effets de bord

  UncertaintyEstimator* = ref object
    ## Quantifie le besoin de vérification ou de test.
    current*: UncertaintyLevel

proc newUncertaintyEstimator*(): UncertaintyEstimator =
  UncertaintyEstimator(current: UncertaintyLevel(cause: 0.5, patch: 0.5, scope: 0.5))

proc estimateFromInput*(est: UncertaintyEstimator, input: string) =
  ## Détecte le flou dans la demande de l'utilisateur.
  let weakSignals = @["peut-être", "je crois", "éventuellement", "pas sûr", "???"]
  for signal in weakSignals:
    if signal in input.toLowerAscii:
      est.current.cause += 0.2
  
  if est.current.cause > 1.0: est.current.cause = 1.0

proc estimateFromCode*(est: UncertaintyEstimator, code: string) =
  ## Détecte le chaos ou la dette technique.
  if code.len > 5000: # Fichier trop gros
    est.current.scope += 0.3
  
  if "TODO" in code:
    est.current.patch += 0.1
    
  if est.current.scope > 1.0: est.current.scope = 1.0

proc globalUncertainty*(est: UncertaintyEstimator): float =
  ## Moyenne pondérée du doute actuel.
  (est.current.cause + est.current.patch + est.current.scope) / 3.0

proc needsClarification*(est: UncertaintyEstimator): bool =
  ## Seuil au-delà duquel l'agent doit demander de l'aide.
  est.globalUncertainty() > 0.8
