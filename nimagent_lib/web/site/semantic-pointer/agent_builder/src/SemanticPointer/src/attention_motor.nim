import arraymancer, ./types, ./layers

proc newAttentionMotor*(dim: int = 512): AttentionMotor =
  new(result)
  result.pointer = randomTensor[float32]([1, dim], 1.0f).normalize()
  result.cortex = initCortexLayer(dim)
  result.reflexThreshold = 0.8f

proc processStimulus*(m: AttentionMotor, stimulus: Tensor[float32]): bool =
  ## Traite un stimulus. Retourne 'true' si un réflexe a été déclenché.
  let similarity = (m.pointer * stimulus.transpose()).sum()
  
  if similarity > m.reflexThreshold:
    m.pointer = stimulus.normalize()
    return true # Réflexe (Capture)
  else:
    m.pointer = m.cortex.processCortical(m.pointer, stimulus)
    return false # Cortical (Évolution)
