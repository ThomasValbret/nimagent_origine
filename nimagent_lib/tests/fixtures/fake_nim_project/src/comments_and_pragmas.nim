proc safeDiv*(a, b: int): int {.inline, noSideEffect.} =
  ## Divise a par b en toute sécurité.
  if b == 0: return 0
  return a div b
