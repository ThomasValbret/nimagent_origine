# ==============================================================================
# NimAgent - Public API Surface Seal Validation
# ==============================================================================

import std/[unittest]
import ../src/nimagent

suite "Public API Surface Seal Validation":

  test "Facade does not leak dangerous internal symbols":
    # Compile-time compiles() check should return false for these internal constructs
    
    # 1. No promotion or sandboxing commands
    check(not compiles(promotePatch(nil, nil)))
    check(not compiles(finalizePromotion(nil, nil)))
    check(not compiles(executePatchInSandbox(nil, nil)))
    
    # 2. No shell or terminal execution commands
    check(not compiles(runCommand(nil, "")))
    check(not compiles(shell("")))
    
    # 3. No approval checkpoints tokens or daemon internals
    check(not compiles(ApprovalToken()))
    check(not compiles(AssistantDaemon()))
    check(not compiles(BackgroundJobKind()))
