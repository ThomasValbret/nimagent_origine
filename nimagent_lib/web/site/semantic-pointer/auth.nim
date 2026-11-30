## auth.nim — Token generation and validation for semantic-pointer

import std/[strutils, times, json, os]
when (NimMajor, NimMinor) < (2, 0):
  import std/sha1
else:
  import checksums/sha1
import ./db

const JWT_SECRET* = getEnv("JWT_SECRET", "semantic-pointer-dev-secret-change-in-production")
const TOKEN_TTL_HOURS = 24

proc makeToken*(user: User): string =
  ## Creates a signed token: userId|username|role|timestamp|signature
  let ts = int(epochTime())
  let data = $user.id & "|" & user.username & "|" & user.role & "|" & $ts
  let sig = $secureHash(data & JWT_SECRET)
  result = data & "|" & sig

proc verifyToken*(token: string): tuple[ok: bool, userId: int, username, role: string] =
  ## Verifies a token signature.
  let parts = token.split("|")
  if parts.len != 5:
    return (false, 0, "", "")
  let userId = parseInt(parts[0])
  let username = parts[1]
  let role = parts[2]
  let ts = parseInt(parts[3])
  let sig = parts[4]
  let data = parts[0] & "|" & parts[1] & "|" & parts[2] & "|" & parts[3]
  let expectedSig = $secureHash(data & JWT_SECRET)
  if expectedSig != sig:
    return (false, 0, "", "")
  let age = int(epochTime()) - ts
  if age > TOKEN_TTL_HOURS * 3600:
    return (false, 0, "", "")
  return (true, userId, username, role)

proc makeAndStoreToken*(db: SpDb; user: User): string =
  let token = makeToken(user)
  discard db.createSession(user.id, token)
  result = token

proc verifyStoredToken*(db: SpDb; token: string): tuple[ok: bool, user: User] =
  ## Verifies token against database (ensures revocation works).
  let (ok, userId, username, role) = verifyToken(token)
  if not ok:
    return (false, User())
  return db.verifySession(token)
