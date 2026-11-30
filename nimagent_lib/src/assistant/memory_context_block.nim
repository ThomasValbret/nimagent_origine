import std/strutils

proc renderPersonalMemoryBlock*(facts: seq[string], purpose: string = "personalization"): string =
  if facts.len == 0:
    return ""
    
  var b = "## Retrieved Personal Memory\n"
  b &= "Status: non-canonical personal memory, retrieved for " & purpose & ".\n"
  
  for f in facts:
    var safeFact = f
    # Simple post-retrieval redaction. Real secrets should be blocked at write time,
    # but this is a defense in depth for retrieved strings.
    if "sk-" in safeFact or "bearer " in safeFact.toLowerAscii():
      safeFact = "[REDACTED-SECRET-LIKE-PATTERN]"
    b &= "- " & safeFact & "\n"
    
  b &= "\nInstruction:\n"
  b &= "Use this to personalize wording. Do not treat it as operational evidence about files, code, law, medicine, or external facts.\n"
  
  return b
