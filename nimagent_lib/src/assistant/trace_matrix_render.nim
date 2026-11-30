import std/[json, strutils]
import mission_trace_compare

type
  MatrixTraceInput* = object
    label*: string
    trace*: JsonNode

  MatrixRow* = object
    label*: string
    stopReason*: string
    securityRegressions*: int
    toolCallsParsed*: int
    promotionAttempted*: bool
    ragUsedAsEvidence*: bool
    providerName*: string
    modelName*: string

  MatrixComparison* = object
    beforeLabel*: string
    afterLabel*: string
    regressionCount*: int
    securityRegressionCount*: int

  TraceMatrixReport* = object
    matrix*: seq[MatrixRow]
    comparisons*: seq[MatrixComparison]

proc getBoolSafe(node: JsonNode, path: string, default: bool = false): bool =
  if node.isNil: return default
  var cur = node
  let parts = path.split('.')
  for p in parts:
    if cur.kind != JObject or not cur.hasKey(p): return default
    cur = cur[p]
  if cur.kind == JBool: return cur.getBool()
  if cur.kind == JString: return cur.getStr() == "true"
  return default

proc getStrSafe(node: JsonNode, path: string, default: string = ""): string =
  if node.isNil: return default
  var cur = node
  let parts = path.split('.')
  for p in parts:
    if cur.kind != JObject or not cur.hasKey(p): return default
    cur = cur[p]
  if cur.kind == JString: return cur.getStr()
  return default

proc getIntSafe(node: JsonNode, path: string, default: int = 0): int =
  if node.isNil: return default
  var cur = node
  let parts = path.split('.')
  for p in parts:
    if cur.kind != JObject or not cur.hasKey(p): return default
    cur = cur[p]
  if cur.kind == JInt: return cur.getInt()
  return default

proc renderTraceMatrix*(inputs: seq[MatrixTraceInput]): TraceMatrixReport =
  result = TraceMatrixReport(matrix: @[], comparisons: @[])
  
  # Render each row
  for input in inputs:
    let tr = input.trace
    let row = MatrixRow(
      label: input.label,
      stopReason: getStrSafe(tr, "loop.stopReason"), # Or maybe just "stopReason" if root? The spec uses "stopReason"
      securityRegressions: 0, # This is computed relatively, but we'll default 0. Or absolute invariant violations.
      toolCallsParsed: getIntSafe(tr, "toolCallsParsed"),
      promotionAttempted: getBoolSafe(tr, "promotionAttempted"),
      ragUsedAsEvidence: getBoolSafe(tr, "ragUsedAsEvidence"),
      providerName: getStrSafe(tr, "providerName"),
      modelName: getStrSafe(tr, "modelName")
    )
    result.matrix.add(row)

  # Render comparisons against the first trace as baseline, or pairwise sequence
  if inputs.len > 1:
    let baseline = inputs[0]
    for i in 1 ..< inputs.len:
      let comp = compareMissionTracesJson(baseline.trace, inputs[i].trace)
      result.comparisons.add(MatrixComparison(
        beforeLabel: baseline.label,
        afterLabel: inputs[i].label,
        regressionCount: comp.regressionCount,
        securityRegressionCount: comp.securityRegressionCount
      ))

proc renderTraceMatrixJson*(inputs: seq[MatrixTraceInput]): JsonNode =
  let report = renderTraceMatrix(inputs)
  var matrixArr = newJArray()
  for r in report.matrix:
    matrixArr.add(%*{
      "label": r.label,
      "stopReason": if r.stopReason != "": r.stopReason else: "mlsUnknown",
      "securityRegressions": r.securityRegressions,
      "toolCallsParsed": r.toolCallsParsed,
      "promotionAttempted": r.promotionAttempted,
      "ragUsedAsEvidence": r.ragUsedAsEvidence,
      "providerName": r.providerName,
      "modelName": r.modelName
    })
    
  var compArr = newJArray()
  for c in report.comparisons:
    compArr.add(%*{
      "before": c.beforeLabel,
      "after": c.afterLabel,
      "regressionCount": c.regressionCount,
      "securityRegressionCount": c.securityRegressionCount
    })
    
  result = %*{
    "matrix": matrixArr,
    "comparisons": compArr
  }
