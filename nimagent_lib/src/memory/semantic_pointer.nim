# nimagent_lib/src/memory/semantic_pointer.nim
## M16: Semantic Pointers (Holographic Reduced Representations)
## Fused with ARE-Nim: Use HRR for binding, but compatible with float32 arrays

import std/[math, sequtils, random]

type
  SemanticPointer* = seq[float32]  ## 512-dim typically
  
  SPBinding* = object
    ## Bound representation: WHO⊛who + WHAT⊛what + WHERE⊛where
    vector*: SemanticPointer
    dimension*: int

const DEFAULT_DIM = 512

proc newSemanticPointer*(dim: int = DEFAULT_DIM, normalize: bool = true): SemanticPointer =
  ## Create random vector 
  result = newSeq[float32](dim)
  for i in 0..<dim:
    result[i] = rand(1.0'f32) - 0.5'f32
  if normalize:
    var norm = 0.0'f32
    for v in result:
      norm += v * v
    norm = sqrt(norm)
    if norm > 0:
      for i in 0..<dim:
        result[i] /= norm

## Circular convolution: binding operation (⊛)
proc circularConvolve*(a, b: SemanticPointer): SemanticPointer =
  ## a ⊛ b = binding
  let dim = a.len
  result = newSeq[float32](dim)
  for i in 0..<dim:
    var sum = 0.0'f32
    for j in 0..<dim:
      let k = (i - j + dim) mod dim
      sum += a[j] * b[k]
    result[i] = sum

## Involution: preparation for unbinding
proc involution*(v: SemanticPointer): SemanticPointer =
  ## v' for unbinding
  result = v
  for i in 1..<v.len div 2:
    swap(result[i], result[v.len - i])

## Dot product similarity
proc dot*(a, b: SemanticPointer): float32 =
  var sum = 0.0'f32
  for i in 0..<min(a.len, b.len):
    sum += a[i] * b[i]
  sum

## Cosine similarity
proc cosineSimilarity*(a, b: SemanticPointer): float32 =
  var dotProd = 0.0'f32
  var normA = 0.0'f32
  var normB = 0.0'f32
  for i in 0..<min(a.len, b.len):
    dotProd += a[i] * b[i]
    normA += a[i] * a[i]
    normB += b[i] * b[i]
  if normA > 0 and normB > 0:
    dotProd / (sqrt(normA) * sqrt(normB))
  else:
    0.0'f32

## Encode ARE-Nim state (4-dim) to Semantic Pointer (512-dim)
proc encodeAREState*(state: array[4, float32], dim: int = DEFAULT_DIM): SemanticPointer =
  ## Lift 4-dim Fourier encoding to high-dim HRR
  result = newSeq[float32](dim)
  ## Simple expansion: repeat and modulate
  for i in 0..<dim:
    let j = i mod 4
    result[i] = state[j] * (rand(1.0'f32) + 0.5'f32)
  
  ## Normalize
  var norm = 0.0'f32
  for v in result:
    norm += v * v
  norm = sqrt(norm)
  if norm > 0:
    for i in 0..<dim:
      result[i] /= norm
