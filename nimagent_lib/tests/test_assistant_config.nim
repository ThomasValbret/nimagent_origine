import std/[unittest, os, strutils]
import ../src/assistant/assistant_config

suite "Passe 49 - Assistant Local Config":
  let configPath = "test_config_local.json"
  
  setup:
    if fileExists(configPath): removeFile(configPath)
    putEnv("TEST_API_KEY", "super_secret_key")
  
  teardown:
    if fileExists(configPath): removeFile(configPath)

  test "test_config_loads_defaults":
    let cfg = getDefaultAssistantConfig()
    check cfg.providerName == "ollama"
    check cfg.maxContextTurns == 5
    check cfg.enablePromotion == false
    
  test "test_config_redacts_api_key":
    var cfg = getDefaultAssistantConfig()
    cfg.apiKeyEnvVar = "TEST_API_KEY"
    let render = renderConfigSafe(cfg)
    check render.contains("[REDACTED]")
    check not render.contains("super_secret_key")
    
  test "test_promotion_disabled_by_default":
    let cfg = getDefaultAssistantConfig()
    check cfg.enablePromotion == false

  test "test_save_load_config":
    var cfg = getDefaultAssistantConfig()
    cfg.providerName = "lmstudio"
    cfg.maxContextTurns = 10
    cfg.saveConfig(configPath)
    
    let loaded = loadConfig(configPath)
    check loaded.providerName == "lmstudio"
    check loaded.maxContextTurns == 10
    check loaded.enablePromotion == false
