## COMPATIBILITY SHIM: utils/compat/server_compat
## Minimal compatibility shim for network/server.nim.
## To be replaced with a proper server module.

type
  ServerCompat* = object
    host*: string
    port*: int