## Agent Control Types
## ===================
## Base types for the agent control module to prevent circular imports.

import std/[asyncdispatch]

type
  ControlConfig* = object
    socket*: bool
    cli*: bool
    port*: int
    ip*: string
    crypto*: bool
    envPath*: string
    configPath*: string
    autoCreateEnvFile*: bool  ## false = ne crée pas agent_env.ini automatiquement

  ControlCommand* = enum
    ccNone, ccProvider, ccTelemetry, ccCrypto, ccTool, ccLogs,
    ccMemory, ccWorkspace, ccPermissions, ccEnv, ccStatus,
    ccReload, ccShutdown, ccShell

  AgentControl* = ref object of RootObj
    ## Opaque handle — callbacks are installed by agent_control.nim
    pollProc*: proc(ctl: AgentControl): Future[void] {.closure.}
    startProc*: proc(ctl: AgentControl): Future[void] {.closure.}
    stopProc*: proc(ctl: AgentControl) {.closure.}
    shutdownCheck*: proc(ctl: AgentControl): bool {.closure.}

proc defaultControlConfig*(): ControlConfig =
  ControlConfig(socket: false, cli: false, port: 9876, ip: "localhost",
                crypto: false, envPath: "", configPath: "", autoCreateEnvFile: false)
