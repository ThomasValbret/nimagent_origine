## gateway_basic.nim
## Example: launching the nimagent gateway server with a custom configuration.

import std/asyncdispatch
import ../src/gateway/server

proc main() {.async.} =
  ## Start the gateway on port 8765 with pre-registered tools.
  echo "Starting nimagent gateway..."
  await startGateway(port = 8765)

when isMainModule:
  waitFor main()
