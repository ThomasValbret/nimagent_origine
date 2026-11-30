
## auth.nim — JWT token generation and verification for semantic-pointer

import std/[json, times, strutils, tables, os, uri]
import jwt
import jwt/private/[claims, jose, utils]
import db_connector/db_sqlite
import ./spdb as db
import checksums/sha1

const JWT_SECRET = block:
  ## Read from environment or use default (change in production)
  let env = getEnv("JWT_SECRET")
  if env.len > 0: env
  else: "semantic-pointer-change-me-in-production"

proc makeToken*(userId: int; username, role: string; ttlHours: int = 24): string =
  ## Generates a signed JWT token with user claims.
  let claimsJson = %*{
    "sub": $userId,
    "usr": username,
    "rol": role,
    "iat": epochTime().int,
    "exp": (epochTime() + float(ttlHours * 3600)).int
  }
  let claims = claimsJson.toClaims()
  let headerJson = %*{"alg": "HS256", "typ": "JWT"}
  let header = headerJson.toHeader()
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

proc extractToken*(header: string): string =
  ## Extract token from Authorization Bearer or Cookie sp_token.
  if header.startsWith("Bearer "):
    return header[7..^1].strip()
  if header.contains("sp_token="):
    for part in header.split(';'):
      let kv = part.strip().split('=', 2)
      if kv.len == 2 and kv[0] == "sp_token":
        return decodeUrl(kv[1])
  result = ""

proc requireAuth*(db: DbConn; header: string): (bool, int, string, string) =
  ## Middleware: validates Authorization Bearer token or cookie.
  ## Returns (success, userId, username, role).
  result = (false, 0, "", "")
  let tokenStr = extractToken(header)
  if tokenStr.len == 0: return
  let (valid, claims) = parseToken(tokenStr)
  if not valid: return
  let (dbValid, userId, username) = verifySession(db, tokenStr)
  if not dbValid: return
  let role = if claims.hasKey("rol"): claims["rol"].getStr() else: "user"
  result = (true, userId, username, role)

proc requireAdmin*(db: DbConn; header: string): bool =
  ## Middleware: requires admin role.
  let (ok, _, _, role) = requireAuth(db, header)
  result = ok and role == "admin"
