## db.nim -- SQLite persistence for semantic-pointer via FFI

{.passL: "-lsqlite3".}

type
  Sqlite3 {.importc: "sqlite3", header: "sqlite3.h", incompleteStruct.} = object
  Sqlite3Stmt {.importc: "sqlite3_stmt", header: "sqlite3.h", incompleteStruct.} = object

proc sqlite3_open(filename: cstring; db: ptr ptr Sqlite3): cint {.importc, header: "sqlite3.h".}
proc sqlite3_close(db: ptr Sqlite3): cint {.importc, header: "sqlite3.h".}
proc sqlite3_exec(db: ptr Sqlite3; sql: cstring; callback: pointer; arg: pointer; errmsg: ptr cstring): cint {.importc, header: "sqlite3.h".}
proc sqlite3_prepare_v2(db: ptr Sqlite3; sql: cstring; nByte: cint; stmt: ptr ptr Sqlite3Stmt; tail: ptr cstring): cint {.importc, header: "sqlite3.h".}
proc sqlite3_step(stmt: ptr Sqlite3Stmt): cint {.importc, header: "sqlite3.h".}
proc sqlite3_column_int(stmt: ptr Sqlite3Stmt; iCol: cint): cint {.importc, header: "sqlite3.h".}
proc sqlite3_column_text(stmt: ptr Sqlite3Stmt; iCol: cint): cstring {.importc, header: "sqlite3.h".}
proc sqlite3_finalize(stmt: ptr Sqlite3Stmt): cint {.importc, header: "sqlite3.h".}
proc sqlite3_errmsg(db: ptr Sqlite3): cstring {.importc, header: "sqlite3.h".}

import std/[strutils, os, times, json]
when (NimMajor, NimMinor) < (2, 0):
  import std/sha1
else:
  import checksums/sha1

type
  User* = object
    id*: int
    username*: string
    passwordHash*: string
    role*: string
    createdAt*: float

  SpDb* = object
    db*: ptr Sqlite3

proc sqliteEscape*(s: string): string =
  result = ""
  for c in s:
    case c:
    of '\x27': result.add("''")
    of '\x22': result.add("\x22\x22")
    of '\x00': discard
    of '\x01'..'\x1F': result.add(" ")
    else: result.add(c)

proc initDb*(path: string = getEnv("DB_PATH", "/tmp/semantic-pointer.db")): SpDb =
  var d: ptr Sqlite3
  let rc = sqlite3_open(cstring(path), addr d)
  if rc != 0:
    raise newException(IOError, "Cannot open SQLite database")
  result.db = d
  var err: cstring
  discard sqlite3_exec(result.db, cstring("CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL, role TEXT DEFAULT \'user\', created_at REAL NOT NULL)"), nil, nil, addr err)
  discard sqlite3_exec(result.db, cstring("CREATE TABLE IF NOT EXISTS sessions (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL, token TEXT UNIQUE NOT NULL, expires_at REAL NOT NULL)"), nil, nil, addr err)
  discard sqlite3_exec(result.db, cstring("CREATE INDEX IF NOT EXISTS idx_sessions_token ON sessions(token)"), nil, nil, addr err)

proc closeDb*(db: SpDb) =
  discard sqlite3_close(db.db)

proc hashPassword*(password: string): string =
  let salt = $epochTime()
  result = $secureHash(password & salt) & ":" & salt

proc verifyPassword*(password, hashStr: string): bool =
  let parts = hashStr.split(":")
  if parts.len != 2: return false
  let salt = parts[1]
  let expected = $secureHash(password & salt) & ":" & salt
  result = expected == hashStr

proc execSqlF*(db: SpDb; sql: string): bool =
  var err: cstring
  let rc = sqlite3_exec(db.db, cstring(sql), nil, nil, addr err)
  result = rc == 0

proc getSingleRow*(db: SpDb; sql: string): seq[string] =
  var stmt: ptr Sqlite3Stmt
  discard sqlite3_prepare_v2(db.db, cstring(sql), cint(sql.len + 1), addr stmt, nil)
  if sqlite3_step(stmt) == 100:
    for i in 0..4:
      let txt = sqlite3_column_text(stmt, cint(i))
      result.add(if txt == nil: "" else: $txt)
  else:
    result = @[""]
  discard sqlite3_finalize(stmt)

proc registerUser*(db: SpDb; username, password, role: string): bool =
  let hash = hashPassword(password)
  let sql = "INSERT INTO users (username, password_hash, role, created_at) VALUES ('" &
    sqliteEscape(username) & "', '" & sqliteEscape(hash) & "', '" &
    sqliteEscape(role) & "', " & $epochTime() & ")"
  result = execSqlF(db, sql)

proc verifyUser*(db: SpDb; username, password: string): tuple[ok: bool, user: User] =
  let sql = "SELECT id, username, password_hash, role, created_at FROM users WHERE username = '" &
    sqliteEscape(username) & "'"
  let row = getSingleRow(db, sql)
  if row[0].len == 0:
    return (false, User())
  if verifyPassword(password, row[2]):
    return (true, User(id: parseInt(row[0]), username: row[1], passwordHash: row[2], role: row[3], createdAt: parseFloat(row[4])))
  return (false, User())

proc countUsers*(db: SpDb): int =
  let row = getSingleRow(db, "SELECT COUNT(*) FROM users")
  if row[0].len > 0: return parseInt(row[0])
  return 0

proc createSession*(db: SpDb; userId: int; token: string; ttlHours: int = 24): bool =
  let sql = "INSERT INTO sessions (user_id, token, expires_at) VALUES (" &
    $userId & ", '" & sqliteEscape(token) & "', " &
    $(epochTime() + float(ttlHours * 3600)) & ")"
  result = execSqlF(db, sql)

proc verifySession*(db: SpDb; token: string): tuple[ok: bool, user: User] =
  let sql = "SELECT u.id, u.username, u.password_hash, u.role, u.created_at FROM sessions s JOIN users u ON s.user_id = u.id WHERE s.token = '" &
    sqliteEscape(token) & "' AND s.expires_at > " & $epochTime()
  let row = getSingleRow(db, sql)
  if row[0].len == 0:
    return (false, User())
  return (true, User(id: parseInt(row[0]), username: row[1], passwordHash: row[2], role: row[3], createdAt: parseFloat(row[4])))

proc deleteSession*(db: SpDb; token: string) =
  discard execSqlF(db, "DELETE FROM sessions WHERE token = '" & sqliteEscape(token) & "'")

proc cleanupExpiredSessions*(db: SpDb) =
  discard execSqlF(db, "DELETE FROM sessions WHERE expires_at < " & $epochTime())
## Additional procs for db.nim — agents table management

proc initAgentsTable*(db: SpDb) =
  ## Creates the agents table if not exists.
  var err: cstring
  discard sqlite3_exec(db.db, cstring(
    "CREATE TABLE IF NOT EXISTS agents (" &
    "id INTEGER PRIMARY KEY AUTOINCREMENT, " &
    "name TEXT UNIQUE NOT NULL, " &
    "provider TEXT NOT NULL, " &
    "model TEXT NOT NULL, " &
    "security_level TEXT DEFAULT 'secStandard', " &
    "config_json TEXT, " &
    "binary_path TEXT, " &
    "status TEXT DEFAULT 'draft', " &
    "created_at REAL NOT NULL)"
  ), nil, nil, addr err)
  discard sqlite3_exec(db.db, cstring(
    "CREATE INDEX IF NOT EXISTS idx_agents_name ON agents(name)"
  ), nil, nil, addr err)

proc createAgentDb*(db: SpDb; name, provider, model, securityLevel, configJson, binaryPath: string): bool =
  let sql = "INSERT INTO agents (name, provider, model, security_level, config_json, binary_path, status, created_at) VALUES ('" &
    sqliteEscape(name) & "', '" & sqliteEscape(provider) & "', '" &
    sqliteEscape(model) & "', '" & sqliteEscape(securityLevel) & "', '" &
    sqliteEscape(configJson) & "', '" & sqliteEscape(binaryPath) & "', 'draft', " &
    $epochTime() & ")"
  result = execSqlF(db, sql)

proc updateAgentDb*(db: SpDb; name, provider, model, securityLevel, configJson, binaryPath, status: string): bool =
  let sql = "UPDATE agents SET provider = '" & sqliteEscape(provider) & "', model = '" &
    sqliteEscape(model) & "', security_level = '" & sqliteEscape(securityLevel) & "', config_json = '" &
    sqliteEscape(configJson) & "', binary_path = '" & sqliteEscape(binaryPath) & "', status = '" &
    sqliteEscape(status) & "' WHERE name = '" & sqliteEscape(name) & "'"
  result = execSqlF(db, sql)

proc deleteAgentDb*(db: SpDb; name: string): bool =
  let sql = "DELETE FROM agents WHERE name = '" & sqliteEscape(name) & "'"
  result = execSqlF(db, sql)

proc getAgentDb*(db: SpDb; name: string): JsonNode =
  let sql = "SELECT id, name, provider, model, security_level, config_json, binary_path, status, created_at FROM agents WHERE name = '" &
    sqliteEscape(name) & "'"
  let row = getSingleRow(db, sql)
  if row[0].len == 0:
    return newJNull()
  result = %*{
    "id": parseInt(row[0]),
    "name": row[1],
    "provider": row[2],
    "model": row[3],
    "securityLevel": row[4],
    "configJson": row[5],
    "binaryPath": row[6],
    "status": row[7],
    "createdAt": parseFloat(row[8])
  }

proc listAgentsDb*(db: SpDb): JsonNode =
  result = newJArray()
  let sql = "SELECT id, name, provider, model, security_level, status, created_at FROM agents ORDER BY created_at DESC"
  var stmt: ptr Sqlite3Stmt
  discard sqlite3_prepare_v2(db.db, cstring(sql), cint(sql.len + 1), addr stmt, nil)
  while sqlite3_step(stmt) == 100:
    result.add(%*{
      "id": sqlite3_column_int(stmt, 0),
      "name": $(sqlite3_column_text(stmt, 1)),
      "provider": $(sqlite3_column_text(stmt, 2)),
      "model": $(sqlite3_column_text(stmt, 3)),
      "securityLevel": $(sqlite3_column_text(stmt, 4)),
      "status": $(sqlite3_column_text(stmt, 5)),
      "createdAt": parseFloat($(sqlite3_column_text(stmt, 6)))
    })
  discard sqlite3_finalize(stmt)
