import std/[unittest, strutils, os, httpclient, asyncdispatch, options, json]
import ../src/assistant/[assistant_daemon, assistant_http_server, assistant_config, assistant_async_runner, assistant_mode_executor, assistant_session_manager]
import ../src/memory/[personal_memory_store, memory_commit_adapter]
import ../src/providers/base

suite "Passe 52 - Local Frontend Static Files":
  let port = 8090
  let baseUrl = "http://127.0.0.1:" & $port
  var srv: AssistantHttpServer
  
  proc serveSafe(s: AssistantHttpServer) {.async.} =
    try:
      await s.serve()
    except OSError:
      discard
      
  setup:
    let deps = AssistantExecutionDeps(provider: none(LLMProvider))
    var cfg = getDefaultAssistantConfig()
    let sm = newAssistantSessionManager(deps, cfg)
    discard sm.createSession("default")
    discard sm.setActiveSession("default")
    srv = newAssistantHttpServer(sm, port)
    asyncCheck serveSafe(srv)
    
  teardown:
    srv.close()
    
  test "test_front_static_files_exist":
    check fileExists("web/index.html")
    check fileExists("web/app.js")
    check fileExists("web/style.css")

  test "test_front_has_chat_form":
    let client = newAsyncHttpClient()
    let resp = waitFor client.request(baseUrl & "/index.html")
    check resp.code == Http200
    let html = waitFor resp.body
    check html.contains("<form id=\"chat-form\">")
    client.close()

  test "test_front_uses_post_chat_endpoint":
    let js = readFile("web/app.js")
    check js.contains("fetch(`${API_BASE}/chat`")
    check js.contains("method: \"POST\"")

  test "test_front_uses_status_endpoint":
    let js = readFile("web/app.js")
    check js.contains("fetch(`${API_BASE}/status`)")

  test "test_front_uses_memory_search_endpoint":
    let js = readFile("web/app.js")
    check js.contains("fetch(`${API_BASE}/memory/search?q=${encodeURIComponent(q)}`)")

  test "test_front_does_not_reference_promotion_endpoint":
    let js = readFile("web/app.js")
    check not js.contains("/patch")
    check not js.contains("/promotion")

  test "test_front_does_not_expose_api_key":
    let js = readFile("web/app.js")
    let html = readFile("web/index.html")
    check not js.contains("NIMAGENT_API_KEY")
    check not html.contains("NIMAGENT_API_KEY")

  test "test_front_does_not_use_remote_urls":
    let js = readFile("web/app.js")
    let html = readFile("web/index.html")
    check not js.contains("https://")
    check not html.contains("https://")
