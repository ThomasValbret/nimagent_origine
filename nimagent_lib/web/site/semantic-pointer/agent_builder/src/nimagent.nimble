# Package
version       = "0.1.0"
author        = "quentin"
description   = "SDK Nim pour agents IA compiles — ReAct, memoire multi-niveaux, outils, essaims et harnais cognitif"
license       = "MIT"
srcDir        = "src"
installExt    = @["nim"]

# Dependencies
requires "nim >= 2.0.0"

# Optional dependencies (uncomment when used):
# requires "nim_kyber >= 0.1.0"   # for -d:useKyber
# requires "nimcrypto >= 0.5.0"  # for -d:useKyber
# requires "chronos >= 4.0.0"    # for -d:useChronos

task test, "Run tests":
  exec "nim c -r tests/test_tools.nim"
  exec "nim c -r tests/test_memory.nim"
  exec "nim c -r tests/test_providers.nim"
  exec "nim c -r tests/test_react.nim"
  exec "nim c -r tests/test_providers_http.nim"
  exec "nim c -r tests/test_token_counter.nim"
