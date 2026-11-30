import std/[unittest, json, asyncdispatch, os, asynchttpserver, httpclient, times, options, osproc]
import ../src/assistant/[assistant_http_server, assistant_session_manager, assistant_daemon, assistant_config, assistant_mode_executor]

suite "Passe 71 - HTTP Project Context Views":
  var srv: AssistantHttpServer
  var sm: AssistantSessionManager
  var client: AsyncHttpClient
  let port = 8089
  let testDir = "./test_http_views"

  createDir(testDir)
  createDir(testDir / "src")
  writeFile(testDir / "src" / "foo.nim", "proc foo() = echo \"foo\"")
  writeFile(testDir / ".env", "SECRET=123")
  writeFile("./test_outside.txt", "outside")
  discard execCmd("cd " & testDir & " && git init && git add src/foo.nim")
  
  let config = AssistantLocalConfig()
  let deps = AssistantExecutionDeps()
  sm = newAssistantSessionManager(deps, config, "./test_sessions")
  discard sm.createSession()
  srv = newAssistantHttpServer(sm, port, "127.0.0.1")
  asyncCheck srv.serve()
  client = newAsyncHttpClient()

  teardown:
    # No teardown per test needed for server
    discard

  test "test_http_skeleton_view_allowed_file":
    # 1. Attach project
    let attachRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/attach", httpMethod = HttpPost, body = $ %*{ "rootPath": getCurrentDir() / "test_http_views" })
    check attachRes.code == Http200
    
    # 2. View skeleton
    let body = %*{ "path": "src/foo.nim" }
    let viewRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/view/skeleton", httpMethod = HttpPost, body = $body)
    echo waitFor viewRes.body
    check viewRes.code == Http200
    let data = parseJson(waitFor viewRes.body)
    check data.hasKey("content")
    check data["kind"].getStr() == "cvSkeleton"
    check data["path"].getStr() == "src/foo.nim"

  test "test_http_symbols_view_allowed_file":
    let attachRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/attach", httpMethod = HttpPost, body = $ %*{ "rootPath": getCurrentDir() / "test_http_views" })
    check attachRes.code == Http200
    
    let body = %*{ "path": "src/foo.nim" }
    let viewRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/view/symbols", httpMethod = HttpPost, body = $body)
    check viewRes.code == Http200
    let data = parseJson(waitFor viewRes.body)
    check data["kind"].getStr() == "cvSymbols"

  test "test_http_raw_range_bounded":
    let attachRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/attach", httpMethod = HttpPost, body = $ %*{ "rootPath": getCurrentDir() / "test_http_views" })
    check attachRes.code == Http200
    
    let body = %*{ "path": "src/foo.nim", "lineStart": 1, "lineEnd": 2 }
    let viewRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/view/raw-range", httpMethod = HttpPost, body = $body)
    check viewRes.code == Http200
    let data = parseJson(waitFor viewRes.body)
    check data["kind"].getStr() == "cvRaw"

  test "test_http_get_views_last":
    let lastRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/views/last", httpMethod = HttpGet)
    check lastRes.code == Http200
    let data = parseJson(waitFor lastRes.body)
    check data.hasKey("kind")
    check data["kind"].getStr() == "cvRaw"

  test "test_http_view_denies_env_file":
    let attachRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/attach", httpMethod = HttpPost, body = $ %*{ "rootPath": getCurrentDir() / "test_http_views" })
    check attachRes.code == Http200
    
    let body = %*{ "path": ".env" }
    let viewRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/view/skeleton", httpMethod = HttpPost, body = $body)
    check viewRes.code == Http403 # Forbidden by policy
    let data = parseJson(waitFor viewRes.body)
    check data.hasKey("error")

  test "test_http_view_denies_outside_project":
    let attachRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/attach", httpMethod = HttpPost, body = $ %*{ "rootPath": getCurrentDir() / "test_http_views" })
    check attachRes.code == Http200
    
    let body = %*{ "path": "../test_outside.txt" }
    let viewRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/view/skeleton", httpMethod = HttpPost, body = $body)
    check viewRes.code == Http403
    let data = parseJson(waitFor viewRes.body)
    check data.hasKey("error")
    
  test "test_http_view_denies_path_traversal":
    let attachRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/attach", httpMethod = HttpPost, body = $ %*{ "rootPath": getCurrentDir() / "test_http_views" })
    check attachRes.code == Http200
    
    let body = %*{ "path": "src/../../test_outside.txt" }
    let viewRes = waitFor client.request("http://127.0.0.1:" & $port & "/project/view/skeleton", httpMethod = HttpPost, body = $body)
    check viewRes.code == Http403
