# test_hub_backend.nim — Test end-to-end du backend hub mémoire

import ../src/memory/backend
import ../src/memory/local_backend
import ../src/memory/hub_backend
import std/[json, times]

proc main() =
  echo "=== Test LocalMemoryBackend ==="

  let backend = newLocalMemoryBackend("test_agent", "/tmp")
  echo "Backend available: ", backend.isAvailable

  # 1. logAction
  backend.logAction(AgentActionRecord(
    timestamp: epochTime(),
    tool: "Read",
    target: "/tmp/test.txt",
    args: "{\"offset\":0}",
    result: "42 lignes lues",
    objective: "verifier le contenu"
  ))
  echo "Action logged."

  # 2. hasBeenDone
  let done = backend.hasBeenDone("Read", "/tmp/test.txt", "{\"offset\":0}")
  echo "hasBeenDone: ", done, " (attendu: true)"

  let notDone = backend.hasBeenDone("Read", "/tmp/other.txt", "{}")
  echo "hasBeenDone (autre): ", notDone, " (attendu: false)"

  # 3. recallContext
  let ctx = backend.recallContext("verifier contenu", limit=3)
  echo "recallContext: ", ctx.len, " entrees"
  for c in ctx:
    echo "  - ", c

  # 4. logDesignDecision
  backend.logDesignDecision(
    target = "Utiliser Nim pour le backend",
    reason = "Compilation native, zero dependance runtime",
    alternativesConsidered = @["Python", "Go", "Rust"]
  )
  echo "Design decision logged."

  # 5. save/load messages
  let data = %*{ "systemPrompt": "test", "messages": [] }
  backend.saveMessages("test_agent", data)
  let loaded = backend.loadMessages("test_agent")
  echo "Messages loaded: ", loaded.kind != JNull

  # 6. Hub backend (si disponible)
  echo "\n=== Test HubMemoryBackend ==="
  let memHub = newHubMemoryBackend("http://localhost:17471")
  echo "Hub URL: ", memHub.url

  if memHub.isAvailable:
    echo "Hub available."
    memHub.logAction(AgentActionRecord(
      timestamp: epochTime(),
      tool: "Read",
      target: "/tmp/test.txt",
      args: "{\"offset\":0}",
      result: "42 lignes lues",
      objective: "verifier le contenu"
    ))
    echo "Hub action logged."
  else:
    echo "Hub offline — skip test hub"

  echo "\n=== TERMINE ==="

when isMainModule:
  main()
