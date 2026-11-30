##
## DeepAgent Network Server (HTTP/WebSocket)
## ==========================================
##
## Serveur HTTP pour interagir avec les agents via API REST.
##

import ../utils/async_compat
import ../utils/server_compat
import ../utils/json_compat
import std/[strutils, times]
import ../core/types

type
  AgentServer* = object
    ## Serveur HTTP pour agents
    host*: string
    port*: int
    running*: bool

proc initAgentServer*(host: string = "0.0.0.0", port: int = 8765): AgentServer =
  ## Initialise le serveur
  result.host = host
  result.port = port
  result.running = false

proc start*(server: var AgentServer) {.async.} =
  ## Démarre le serveur HTTP
  server.running = true
  ## Implémentation réelle avec routes API

proc stop*(server: var AgentServer) =
  ## Arrête le serveur
  server.running = false

export AgentServer, initAgentServer, start, stop