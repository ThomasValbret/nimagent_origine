import arraymancer

type
  CortexLayer* = ref object
    weights*: Tensor[float32]
    bias*: Tensor[float32]

  AttentionMotor* = ref object
    pointer*: Tensor[float32]
    cortex*: CortexLayer
    reflexThreshold*: float32
