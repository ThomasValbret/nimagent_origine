
## auth.nim — JWT token generation and verification for semantic-pointer

import std/[json, times, strutils, sha1, tables]
import jwt
import jwt/private/[claims, jose, utils]
import db

const JWT_SECRET = block:
  ## Read from environment or use default (change in production)
  let env = getEnv("JWT_SECRET")
  if env.len > 0: env
  else: "semantic-pointer-change-me-in-production"

proc makeToken*(userId: int; username, role: string; ttlHours: int = 24): string =
  ## Generates a signed JWT token with user claims.
  let claims = %*{
    "sub": $userId,
    "usr": username,
    "rol": role,
    "iat": epochTime().int,
    "exp": (epochTime() + float(ttlHours * 3600)).int
  }.toClaims()
  let header = %*{"alg": "HS256", "typ": "JWT"}.toHeader()
  var token = initJWT(header, claims)
  token.sign(JWT_SECRET)
  result = $token

proc parseToken*(tokenStr: string): (bool, JsonNode) =
  ## Verifies a token string. Returns (valid, claimsJson).
  try:
    let token = toJWT(tokenStr)
    if not verify(token, JWT_SECRET, HS256):
      return (false, nil)
    verifyTimeClaims(token)
    var claimsJson = newJObject()
    for key, claim in token.claims:
      claimsJson[key] = %claim
    return (true, claimsJson)
  except:
    return (false, nil)

proc requireAuth*(db: DbConn; authHeader: string): (bool, int, string, string) =
  ## Middleware: validates Authorization Bearer token.
  ## Returns (success, userId, username, role).
  result = (false, 0, "", "")
  if not authHeader.startsWith("Bearer "): return
  let tokenStr = authHeader[7..^1].strip()
  if tokenStr.len == 0: return
  let (valid, claims) = parseToken(tokenStr)
  if not valid: return
  # Also verify session exists in DB
  let (dbValid, userId, username) = verifySession(db, tokenStr)
  if not dbValid: return
  let role = if claims.hasKey("rol"): claims["rol"].getStr() else: "user"
  result = (true, userId, username, role)

proc requireAdmin*(db: DbConn; authHeader: string): bool =
  ## Middleware: requires admin role.
  let (ok, _, _, role) = requireAuth(db, authHeader)
  result = ok and role == "admin"
