import arraymancer, ./types

proc initCortexLayer*(dim: int): CortexLayer =
  CortexLayer(
    weights: randomTensor[float32]([dim, dim], 1.0f),
    bias: zeros[float32]([1, dim])
  )

proc processCortical*(layer: CortexLayer, pointer: Tensor[float32], stimulus: Tensor[float32]): Tensor[float32] =
  ## Traitement cortical lent (intégration et sigmoid)
  let activation = (pointer * layer.weights + layer.bias).sigmoid()
  return (activation + (stimulus * 0.1f)).normalize()
