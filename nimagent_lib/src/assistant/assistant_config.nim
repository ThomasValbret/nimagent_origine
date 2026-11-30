import std/[json, os, strutils, options]

type
  AssistantLocalConfig* = object
    providerName*: string
    modelName*: string
    baseUrl*: string
    apiKeyEnvVar*: string
    memoryPath*: string
    workspaceRoot*: string
    auditDir*: string
    maxContextTurns*: int
    enableSubagents*: bool
    enablePatchPipeline*: bool
    enablePromotion*: bool

proc getDefaultAssistantConfig*(): AssistantLocalConfig =
  result = AssistantLocalConfig(
    providerName: "ollama",
    modelName: "qwen3-coder-next",
    baseUrl: "http://localhost:11434",
    apiKeyEnvVar: "NIMAGENT_API_KEY",
    memoryPath: "assistant_memory.json",
    workspaceRoot: "./workspace",
    auditDir: "./audits",
    maxContextTurns: 5,
    enableSubagents: false,
    enablePatchPipeline: false,
    enablePromotion: false
  )

proc loadConfig*(path: string): AssistantLocalConfig =
  result = getDefaultAssistantConfig()
  if fileExists(path):
    let data = parseFile(path)
    if data.hasKey("providerName"): result.providerName = data["providerName"].getStr()
    if data.hasKey("modelName"): result.modelName = data["modelName"].getStr()
    if data.hasKey("baseUrl"): result.baseUrl = data["baseUrl"].getStr()
    if data.hasKey("apiKeyEnvVar"): result.apiKeyEnvVar = data["apiKeyEnvVar"].getStr()
    if data.hasKey("memoryPath"): result.memoryPath = data["memoryPath"].getStr()
    if data.hasKey("workspaceRoot"): result.workspaceRoot = data["workspaceRoot"].getStr()
    if data.hasKey("auditDir"): result.auditDir = data["auditDir"].getStr()
    if data.hasKey("maxContextTurns"): result.maxContextTurns = data["maxContextTurns"].getInt()
    if data.hasKey("enableSubagents"): result.enableSubagents = data["enableSubagents"].getBool()
    if data.hasKey("enablePatchPipeline"): result.enablePatchPipeline = data["enablePatchPipeline"].getBool()
    if data.hasKey("enablePromotion"): result.enablePromotion = data["enablePromotion"].getBool()

proc saveConfig*(config: AssistantLocalConfig, path: string) =
  let data = %*{
    "providerName": config.providerName,
    "modelName": config.modelName,
    "baseUrl": config.baseUrl,
    "apiKeyEnvVar": config.apiKeyEnvVar,
    "memoryPath": config.memoryPath,
    "workspaceRoot": config.workspaceRoot,
    "auditDir": config.auditDir,
    "maxContextTurns": config.maxContextTurns,
    "enableSubagents": config.enableSubagents,
    "enablePatchPipeline": config.enablePatchPipeline,
    "enablePromotion": config.enablePromotion
  }
  writeFile(path, $data)

proc renderConfigSafe*(config: AssistantLocalConfig): string =
  result = "Configuration Active:\n"
  result &= "- provider: " & config.providerName & "\n"
  result &= "- model: " & config.modelName & "\n"
  result &= "- baseUrl: " & config.baseUrl & "\n"
  result &= "- apiKeyEnvVar: " & config.apiKeyEnvVar & "\n"
  
  let keyVal = getEnv(config.apiKeyEnvVar, "")
  if keyVal != "":
    result &= "- apiKey: [REDACTED]\n"
  else:
    result &= "- apiKey: [NOT SET]\n"
    
  result &= "- memoryPath: " & config.memoryPath & "\n"
  result &= "- workspaceRoot: " & config.workspaceRoot & "\n"
  result &= "- auditDir: " & config.auditDir & "\n"
  result &= "- maxContextTurns: " & $config.maxContextTurns & "\n"
  result &= "- enableSubagents: " & $config.enableSubagents & "\n"
  result &= "- enablePatchPipeline: " & $config.enablePatchPipeline & "\n"
  result &= "- enablePromotion: " & $config.enablePromotion
