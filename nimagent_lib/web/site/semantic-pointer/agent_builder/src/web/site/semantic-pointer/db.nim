
## db.nim — SQLite persistence for semantic-pointer

import std/[db_sqlite, json, strutils, times, sha1, os]

type
  User* = object
    id*: int
    username*: string
    passwordHash*: string
    role*: string
    createdAt*: float

  Session* = object
    id*: int
    userId*: int
    token*: string
    expiresAt*: float

proc initDb*(path: string): DbConn =
  ## Creates or opens the SQLite database.
  let dir = parentDir(path)
  if dir.len > 0 and not dirExists(dir):
    createDir(dir)
  result = open(path, "", "", "")
  result.exec("""
    CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      role TEXT NOT NULL DEFAULT 'user',
      created_at REAL
    );
    CREATE TABLE IF NOT EXISTS sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      token TEXT UNIQUE NOT NULL,
      expires_at REAL,
      FOREIGN KEY(user_id) REFERENCES users(id)
    );
    CREATE INDEX IF NOT EXISTS idx_sessions_token ON sessions(token);
    CREATE INDEX IF NOT EXISTS idx_sessions_expires ON sessions(expires_at);
  """)

proc hashPassword*(password: string): string =
  ## Simple SHA-1 based hash with random salt.
  let salt = $getTime().toUnix() & $rand(1000000)
  result = $secureHash(password & salt) & ":" & salt

proc verifyPassword*(password, hashStr: string): bool =
  ## Verifies a password against its hash.
  let parts = hashStr.split(':')
  if parts.len != 2: return false
  let expected = parts[0]
  let salt = parts[1]
  result = ($secureHash(password & salt)) == expected

proc registerUser*(db: DbConn; username, password, role: string): bool =
  ## Registers a new user. Returns false if username already taken.
  try:
    let hash = hashPassword(password)
    db.exec(sql"INSERT INTO users (username, password_hash, role, created_at) VALUES (?, ?, ?, ?)",
      username, hash, role, epochTime())
    return true
  except DbError:
    return false

proc getUserByName*(db: DbConn; username: string): User =
  ## Retrieves a user by username. Returns empty if not found.
  let row = db.getRow(sql"SELECT id, username, password_hash, role, created_at FROM users WHERE username = ?", username)
  if row[0].len == 0: return User()
  result = User(
    id: row[0].parseInt(),
    username: row[1],
    passwordHash: row[2],
    role: row[3],
    createdAt: row[4].parseFloat()
  )

proc verifyUser*(db: DbConn; username, password: string): (bool, int, string) =
  ## Returns (success, userId, role).
  let user = getUserByName(db, username)
  if user.id == 0: return (false, 0, "")
  if not verifyPassword(password, user.passwordHash): return (false, 0, "")
  return (true, user.id, user.role)

proc createSession*(db: DbConn; userId: int; token: string; ttlHours: int = 24): bool =
  ## Creates a new session with TTL.
  try:
    let expires = epochTime() + float(ttlHours * 3600)
    db.exec(sql"INSERT INTO sessions (user_id, token, expires_at) VALUES (?, ?, ?)",
      userId, token, expires)
    return true
  except DbError:
    return false

proc verifySession*(db: DbConn; token: string): (bool, int, string) =
  ## Returns (valid, userId, username).
  let row = db.getRow(sql"""
    SELECT s.user_id, u.username
    FROM sessions s
    JOIN users u ON s.user_id = u.id
    WHERE s.token = ? AND s.expires_at > ?
  """, token, epochTime())
  if row[0].len == 0: return (false, 0, "")
  return (true, row[0].parseInt(), row[1])

proc deleteSession*(db: DbConn; token: string) =
  ## Revokes a session.
  db.exec(sql"DELETE FROM sessions WHERE token = ?", token)

proc cleanupExpiredSessions*(db: DbConn) =
  ## Removes expired sessions.
  db.exec(sql"DELETE FROM sessions WHERE expires_at < ?", epochTime())

proc countUsers*(db: DbConn): int =
  let row = db.getRow(sql"SELECT COUNT(*) FROM users")
  result = row[0].parseInt()

proc countSessions*(db: DbConn): int =
  let row = db.getRow(sql"SELECT COUNT(*) FROM sessions")
  result = row[0].parseInt()
