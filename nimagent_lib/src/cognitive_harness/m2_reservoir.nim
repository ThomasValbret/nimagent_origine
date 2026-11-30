##
## M2: Low-Dimensional Recurrent State Dynamics / Integration / Quasi-Attractors
##
## Responsabilité: maintenir un état latent stable (x_t) avec:
## - Intégration temporelle progressive
## - Attracteurs pour persistance de contexte
## - Hystérésis pour éviter oscillations
##
## Contrainte NON déléguable à LLM:
## - Doit fournir dynamique stable avec invariants
## - Pas de "drift" sans signal d'erreur exploitable
## - Dimension effective basse (mesurable)
##

import std/[math, tables, times, random]
import ../reflexive/harness_types

type
  AttractorState* = enum
    asUnstable,      ## En transition
    asSettling,      ## Convergence vers attracteur
    asStable         ## Attracteur atteint

  StateM2* = object
    ## M2: État latent récurrent
    latent*: LatentState           ## État depuis harness_types
    
    # Paramètres du réservoir
    reservoir_size*: int           ## Dimension (e.g., 64)
    leak_rate*: float              ## Taux de fuite (0-1)
    spectral_radius*: float        ## Rayon spectral (stabilité)
    
    # Matrices internes (simplifiées - RNN écho)
    w_in*: seq[seq[float]]         ## Poids entrée
    w_res*: seq[seq[float]]       ## Poids récurrents
    w_fb*: seq[float]             ## Feedback (si présent)
    
    # État dynamique
    internal_activation*: seq[float]  ## Activation interne réservoir
    new_activation_buffer*: seq[float]  ## Pre-allocated buffer (optimization)
    attractor_state*: AttractorState ## État de convergence
    integration_constant*: float    ## TAU - constante de temps

# Forward declarations
proc updateAttractorState*(s: var StateM2)

proc initStateM2*(dim: int = 64, 
                  leak: float = 0.3,
                  spectral: float = 0.95): StateM2 =
  ## Initialise M2 avec réservoir écho
  
  var wIn = newSeq[seq[float]](dim)
  var wRes = newSeq[seq[float]](dim)
  
  # Initialisation aléatoire simplifiée
  for i in 0..<dim:
    wIn[i] = newSeq[float](dim)
    wRes[i] = newSeq[float](dim)
    for j in 0..<dim:
      wIn[i][j] = rand(1.0) - 0.5
      wRes[i][j] = (rand(1.0) - 0.5) / sqrt(dim.float)
  
  # Normalisation spectrale approximative
  for i in 0..<dim:
    for j in 0..<dim:
      wRes[i][j] *= spectral / 0.5  # Approximation
  
  let activation = newSeq[float](dim)
  var latent = initLatentState(dim)
  latent.activation = activation
  
  StateM2(
    latent: latent,
    reservoir_size: dim,
    leak_rate: leak,
    spectral_radius: spectral,
    w_in: wIn,
    w_res: wRes,
    w_fb: newSeq[float](dim),
    internal_activation: activation,
    new_activation_buffer: newSeq[float](dim),  ## Pre-allocated
    attractor_state: asUnstable,
    integration_constant: 1.0 / (1.0 - leak)  # Temps caractéristique
  )

proc activate*(s: var StateM2, input: seq[float], 
               strength: float = 1.0, v1: float = 0.5) =
  ## Met à jour l'état latent avec nouvelle entrée
  ## strength: force du signal (0-1)
  ## v1: précision (haut = integration rapide, bas = conservatif)
  
  let dim = s.reservoir_size
  
  # Nouvelle activation = (1-leak) * ancienne + leak * (tanh(W_in*input + W_res*old))
  ## Réutilise le buffer pré-alloué (optimisation - évite allocation par cycle)
  var newActivation = s.new_activation_buffer
  
  # Optionnel: décommenter pour détecter bugs de taille
  # assert newActivation.len == dim, "Buffer size mismatch!"
  
  for i in 0..<dim:
    var sumIn = 0.0
    var sumRes = 0.0
    
    # Contribution entrée - UNROLLED by 4 for performance
    let inputLen = min(input.len, dim)
    let inputAligned = inputLen - (inputLen mod 4)
    var jIn = 0
    while jIn < inputAligned:
      sumIn += s.w_in[i][jIn+0] * input[jIn+0]
      sumIn += s.w_in[i][jIn+1] * input[jIn+1]
      sumIn += s.w_in[i][jIn+2] * input[jIn+2]
      sumIn += s.w_in[i][jIn+3] * input[jIn+3]
      jIn += 4
    ## Cleanup
    for k in jIn..<inputLen:
      sumIn += s.w_in[i][k] * input[k]
    
    # Contribution récurrente - UNROLLED by 4 for performance
    ## Manual unroll reduces loop overhead for O(n²) reservoir
    ## dim=64, so 64/4 = 16 iterations of unrolled body
    var j = 0
    let dimAligned = dim - (dim mod 4)  ## Align to multiple of 4
    
    while j < dimAligned:
      sumRes += s.w_res[i][j+0] * s.internal_activation[j+0]
      sumRes += s.w_res[i][j+1] * s.internal_activation[j+1]
      sumRes += s.w_res[i][j+2] * s.internal_activation[j+2]
      sumRes += s.w_res[i][j+3] * s.internal_activation[j+3]
      j += 4
    
    ## Cleanup for any remaining elements
    for k in j..<dim:
      sumRes += s.w_res[i][k] * s.internal_activation[k]
    
    # Activation non-linéaire
    let netInput = sumIn * strength + sumRes
    newActivation[i] = tanh(netInput)
    
    # Intégration avec fuite (modulée par V1: haute precision = moins de fuite)
    let effectiveLeak = s.leak_rate * (0.5 + 0.5 * v1)
    s.internal_activation[i] = (1.0 - effectiveLeak) * s.internal_activation[i] + 
                              effectiveLeak * newActivation[i]
  
  # Copie vers LatentState
  s.latent.activation = s.internal_activation
  
  ## Mise à jour circular buffer (optimisé - O(1) au lieu de O(n))
  let idx = s.latent.history_head
  s.latent.activation_history.data[idx] = s.internal_activation
  s.latent.history_head = (idx + 1) mod 20
  if s.latent.history_count < 20:
    s.latent.history_count += 1
  
  # Mise à jour temps d'intégration
  s.latent.integration_time += 1.0
  
  # Détection attracteur (stabilité)
  s.updateAttractorState()

proc updateAttractorState*(s: var StateM2) =
  ## Détecte si on est dans un attracteur (stabilité temporelle)
  if s.latent.history_count < 5:
    s.attractor_state = asUnstable
    s.latent.stability = 0.0
    return
  
  # Variance récente des activations - utiliser buffer circulaire
  let hist = s.latent.activation_history
  let head = s.latent.history_head
  let count = s.latent.history_count
  
  # Récupérer les 5 derniers éléments
  var recent: array[5, int]  # Indices dans le buffer
  for i in 0..<5:
    let idx = (head - 1 - i + 20) mod 20
    if i < count:
      recent[i] = idx
    else:
      recent[i] = recent[0]  # Fallback
  
  var totalVar = 0.0
  
  for dim_idx in 0..<s.reservoir_size:
    var dimVar = 0.0
    var mean = 0.0
    for t in 0..<5:
      mean += hist[recent[t]][dim_idx]
    mean /= 5.0
    
    for t in 0..<5:
      dimVar += (hist[recent[t]][dim_idx] - mean) ^ 2
    totalVar += dimVar / 5.0
  
  totalVar /= s.reservoir_size.float
  
  # Seuil de stabilité
  if totalVar < 0.01:
    s.attractor_state = asStable
    s.latent.stability = 1.0
  elif totalVar < 0.1:
    s.attractor_state = asSettling
    s.latent.stability = 0.5
  else:
    s.attractor_state = asUnstable
    s.latent.stability = 0.0

proc getStateDistance*(s1, s2: StateM2): float =
  ## Distance entre deux états (pour switching detection)
  if s1.internal_activation.len != s2.internal_activation.len:
    return Inf
  
  var sumSq = 0.0
  for i in 0..<s1.internal_activation.len-1:
    let diff = s1.internal_activation[i] - s2.internal_activation[i]
    sumSq += diff * diff
  
  return sqrt(sumSq / s1.internal_activation.len.float)

proc reset*(s: var StateM2, soft: bool = true) =
  ## Réinitialisation de l'état
  ## hard: remise à zéro complète
  ## soft: retour à attracteur neutre (conservant un peu d'histoire)
  
  if soft:
    # Atténuation partielle (hysteresis)
    for i in 0..<s.internal_activation.len-1:
      s.internal_activation[i] *= 0.5
  else:
    for i in 0..<s.internal_activation.len-1:
      s.internal_activation[i] = 0.0
  
  s.latent.activation = s.internal_activation
  s.attractor_state = asUnstable
  s.latent.stability = 0.0

proc setFocus*(s: var StateM2, focus: string, bindings: Table[string, string]) =
  ## Définit le focus courant et les bindings actifs
  s.latent.current_focus = focus
  s.latent.active_bindings = bindings

proc getEffectiveDimension*(s: StateM2): int =
  ## Calcule la "dimension effective" par PCA approximatif
  ## (pour validation: doit rester basse)
  
  if s.latent.history_count < 10:
    return s.reservoir_size
  
  # Variance totale comme proxy de dimension
  var totalVar = 0.0
  let n_samples = s.latent.history_count
  let dim = s.reservoir_size
  
  for i in 0..<dim-1:
    var mean = 0.0
    for t in 0..<n_samples-1:
      mean += s.latent.activation_history[t][i]
    mean /= n_samples.float
    
    var var_i = 0.0
    for t in 0..<n_samples-1:
      var_i += (s.latent.activation_history[t][i] - mean) ^ 2
    totalVar += var_i / n_samples.float
  
  # Dimension effective = variance totale / variance moyenne par dimension
  let avgVar = totalVar / dim.float
  if avgVar < 0.001:
    return 1
  
  return int(totalVar / avgVar)

proc isPersistent*(s: StateM2, minStability: float = 0.7): bool =
  ## Vérifie si l'état est persistant (dans attracteur)
  s.latent.stability >= minStability
