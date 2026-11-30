import unittest
import std/[os, strutils]

suite "Docs Publication Claims":
  setup:
    let rootDir = getCurrentDir()
  
  test "Check required claims and absent forbidden claims":
    let readme = readFile(rootDir / "README.md")
    let safety = readFile(rootDir / "docs/SAFETY_MODEL.md")
    
    # 1. No claim "production ready" (except maybe in "not production ready" but let's just make sure "production-stable" is there with a "not")
    check "production ready" notin readme.toLowerAscii()
    check "not production-stable yet" in readme.toLowerAscii()
    
    # 2. Mention clear BETA/RC
    check "beta" in readme.toLowerAscii()
    
    # 3. Mention clear "not an auto-promotion"
    check "not an auto-promotion coding agent" in readme.toLowerAscii()
    
    # 4. RAG is hint, not evidence
    check "rag is a hint, never evidence" in safety.toLowerAscii() or "rag is hint, not evidence" in safety.toLowerAscii()
    
    # 5. Background Jobs are read-only / bounded
    let bgJobs = readFile(rootDir / "docs/BACKGROUND_JOBS.md")
    check "read-only" in bgJobs.toLowerAscii()
    
    # 6. Promotion finale exige ApprovalCheckpoint + FinalPromotionGate
    check "approvalcheckpoint" in safety.toLowerAscii()
    check "finalpromotiongate" in safety.toLowerAscii()
    
    # 7. Invariant secureHash/contentHash
    check "securehash" in safety.toLowerAscii()
    check "contenthash" in safety.toLowerAscii()
    check "never nim's native hash()" in safety.toLowerAscii() or "never nim's native `hash()`" in safety.toLowerAscii()

