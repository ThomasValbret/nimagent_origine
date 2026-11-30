
## db.nim — SQLite persistence for semantic-pointer

import db_connector/db_sqlite
import std/[strutils, times, os, random]
import checksums/sha1

type
  User* = object
    id*: int
    username*: string
    passwordHash*: string
    role*: string
    status*: string  ## 'pending' | 'active'
    createdAt*: float

  Invite* = object
    id*: int
    token*: string
    email*: string
    role*: string
    createdBy*: int
    used*: bool
    createdAt*: float

  Agent* = object
    id*: int
    name*: string
    configJson*: string
    binaryPath*: string
    status*: string
    createdAt*: float

  Mission* = object
    id*: int
    title*: string
    objective*: string
    context*: string
    status*: string
    priority*: string
    recurrence*: string
    intervalMinutes*: int
    tags*: string
    templateId*: string
    notes*: string
    paused*: int
    historyJson*: string
    stepsJson*: string
    completionRatio*: float
    agentsJson*: string
    createdAt*: float

  BuilderConfig* = object
    id*: int
    name*: string
    sourceCode*: string
    binaryPath*: string
    compileLogs*: string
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
  result.exec(sql"""CREATE TABLE IF NOT EXISTS users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password_hash TEXT NOT NULL,
      role TEXT NOT NULL DEFAULT 'user',
      status TEXT NOT NULL DEFAULT 'pending',
      created_at REAL
    )""")
  try:
    result.exec(sql"ALTER TABLE users ADD COLUMN status TEXT NOT NULL DEFAULT 'pending'")
  except DbError: discard
  result.exec(sql"""CREATE TABLE IF NOT EXISTS sessions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      token TEXT UNIQUE NOT NULL,
      expires_at REAL,
      FOREIGN KEY(user_id) REFERENCES users(id)
    )""")
  result.exec(sql"""CREATE TABLE IF NOT EXISTS agents (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT UNIQUE NOT NULL,
      config_json TEXT,
      binary_path TEXT,
      status TEXT NOT NULL DEFAULT 'idle',
      created_at REAL
    )""")
  result.exec(sql"""CREATE TABLE IF NOT EXISTS missions (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      objective TEXT,
      context TEXT,
      status TEXT NOT NULL DEFAULT 'Idle',
      priority TEXT NOT NULL DEFAULT 'mpNormal',
      recurrence TEXT NOT NULL DEFAULT 'mrOnce',
      interval_minutes INTEGER NOT NULL DEFAULT 0,
      tags TEXT,
      template_id TEXT,
      notes TEXT,
      paused INTEGER NOT NULL DEFAULT 0,
      history_json TEXT,
      steps_json TEXT,
      completion_ratio REAL NOT NULL DEFAULT 0.0,
      agents_json TEXT,
      created_at REAL
    )""")
  # Migrate old schema
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN context TEXT")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN priority TEXT NOT NULL DEFAULT 'mpNormal'")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN recurrence TEXT NOT NULL DEFAULT 'mrOnce'")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN interval_minutes INTEGER NOT NULL DEFAULT 0")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN tags TEXT")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN template_id TEXT")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN notes TEXT")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN paused INTEGER NOT NULL DEFAULT 0")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN history_json TEXT")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN steps_json TEXT")
  except DbError: discard
  try:
    result.exec(sql"ALTER TABLE missions ADD COLUMN completion_ratio REAL NOT NULL DEFAULT 0.0")
  except DbError: discard
  result.exec(sql"""CREATE TABLE IF NOT EXISTS builder_configs (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT UNIQUE NOT NULL,
      source_code TEXT,
      binary_path TEXT,
      compile_logs TEXT,
      created_at REAL
    )""")
  result.exec(sql"CREATE INDEX IF NOT EXISTS idx_sessions_token ON sessions(token)")
  result.exec(sql"CREATE INDEX IF NOT EXISTS idx_sessions_expires ON sessions(expires_at)")
  result.exec(sql"""CREATE TABLE IF NOT EXISTS invites (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      token TEXT UNIQUE NOT NULL,
      email TEXT,
      role TEXT NOT NULL DEFAULT 'user',
      created_by INTEGER NOT NULL,
      used INTEGER NOT NULL DEFAULT 0,
      created_at REAL
    )""")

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

proc registerUser*(db: DbConn; username, password, role: string; status: string = "pending"): bool =
  ## Registers a new user. Returns false if username already taken.
  try:
    let hash = hashPassword(password)
    db.exec(sql"INSERT INTO users (username, password_hash, role, status, created_at) VALUES (?, ?, ?, ?, ?)",
      username, hash, role, status, epochTime())
    return true
  except DbError:
    return false

proc setUserStatus*(db: DbConn; username, status: string): bool =
  ## Updates user status (pending/active). Returns false if user not found.
  try:
    db.exec(sql"UPDATE users SET status = ? WHERE username = ?", status, username)
    return true
  except DbError:
    return false

proc listPendingUsers*(db: DbConn): seq[User] =
  ## Lists all users with status 'pending'.
  for row in db.fastRows(sql"SELECT id, username, password_hash, role, status, created_at FROM users WHERE status = 'pending' ORDER BY created_at"):
    result.add(User(
      id: row[0].parseInt(),
      username: row[1],
      passwordHash: row[2],
      role: row[3],
      status: row[4],
      createdAt: row[5].parseFloat()
    ))

proc listAllUsers*(db: DbConn): seq[User] =
  for row in db.fastRows(sql"SELECT id, username, password_hash, role, status, created_at FROM users ORDER BY created_at DESC"):
    result.add(User(
      id: row[0].parseInt(), username: row[1], passwordHash: row[2],
      role: row[3], status: row[4], createdAt: row[5].parseFloat()
    ))

proc getUserByName*(db: DbConn; username: string): User =
  ## Retrieves a user by username. Returns empty if not found.
  let row = db.getRow(sql"SELECT id, username, password_hash, role, status, created_at FROM users WHERE username = ?", username)
  if row[0].len == 0: return User()
  result = User(
    id: row[0].parseInt(),
    username: row[1],
    passwordHash: row[2],
    role: row[3],
    status: row[4],
    createdAt: row[5].parseFloat()
  )

proc verifyUser*(db: DbConn; username, password: string): (bool, int, string, string) =
  ## Returns (success, userId, role, status).
  let user = getUserByName(db, username)
  if user.id == 0: return (false, 0, "", "")
  if not verifyPassword(password, user.passwordHash): return (false, 0, "", "")
  return (true, user.id, user.role, user.status)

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
  ## Returns (valid, userId, username). Rejects pending/banned users.
  let row = db.getRow(sql"""
    SELECT s.user_id, u.username
    FROM sessions s
    JOIN users u ON s.user_id = u.id
    WHERE s.token = ? AND s.expires_at > ? AND u.status = 'active'
  """, token, epochTime())
  if row[0].len == 0: return (false, 0, "")
  return (true, row[0].parseInt(), row[1])

proc deleteSession*(db: DbConn; token: string) =
  ## Revokes a session.
  db.exec(sql"DELETE FROM sessions WHERE token = ?", token)

proc cleanupExpiredSessions*(db: DbConn) =
  ## Removes expired sessions.
  db.exec(sql"DELETE FROM sessions WHERE expires_at < ?", epochTime())

# ─── Invites CRUD ───
proc createInvite*(db: DbConn; token, email, role: string; createdBy: int): bool =
  try:
    db.exec(sql"INSERT INTO invites (token, email, role, created_by, used, created_at) VALUES (?, ?, ?, ?, ?, ?)",
      token, email, role, $createdBy, $0, epochTime())
    return true
  except DbError:
    return false

proc getInviteByToken*(db: DbConn; token: string): Invite =
  let row = db.getRow(sql"SELECT id, token, email, role, created_by, used, created_at FROM invites WHERE token = ?", token)
  if row[0].len == 0: return Invite()
  result = Invite(
    id: row[0].parseInt(), token: row[1], email: row[2], role: row[3],
    createdBy: row[4].parseInt(), used: row[5].parseInt() != 0, createdAt: row[6].parseFloat()
  )

proc listInvites*(db: DbConn): seq[Invite] =
  for row in db.fastRows(sql"SELECT id, token, email, role, created_by, used, created_at FROM invites ORDER BY created_at DESC"):
    result.add(Invite(
      id: row[0].parseInt(), token: row[1], email: row[2], role: row[3],
      createdBy: row[4].parseInt(), used: row[5].parseInt() != 0, createdAt: row[6].parseFloat()
    ))

proc markInviteUsed*(db: DbConn; token: string): bool =
  try:
    db.exec(sql"UPDATE invites SET used = 1 WHERE token = ?", token)
    return true
  except DbError:
    return false

proc countUsers*(db: DbConn): int =
  let row = db.getRow(sql"SELECT COUNT(*) FROM users")
  result = row[0].parseInt()

proc countSessions*(db: DbConn): int =
  let row = db.getRow(sql"SELECT COUNT(*) FROM sessions")
  result = row[0].parseInt()

# ─── Agents CRUD ───
proc createAgent*(db: DbConn; name, configJson, binaryPath: string): bool =
  try:
    db.exec(sql"INSERT INTO agents (name, config_json, binary_path, status, created_at) VALUES (?, ?, ?, ?, ?)",
      name, configJson, binaryPath, "idle", epochTime())
    return true
  except DbError:
    return false

proc listAgents*(db: DbConn): seq[Agent] =
  for row in db.fastRows(sql"SELECT id, name, config_json, binary_path, status, created_at FROM agents ORDER BY created_at DESC"):
    result.add(Agent(
      id: row[0].parseInt(), name: row[1], configJson: row[2],
      binaryPath: row[3], status: row[4], createdAt: row[5].parseFloat()
    ))

proc getAgentById*(db: DbConn; id: int): Agent =
  let row = db.getRow(sql"SELECT id, name, config_json, binary_path, status, created_at FROM agents WHERE id = ?", $id)
  if row[0].len == 0: return Agent()
  result = Agent(
    id: row[0].parseInt(), name: row[1], configJson: row[2],
    binaryPath: row[3], status: row[4], createdAt: row[5].parseFloat()
  )

proc updateAgentStatus*(db: DbConn; id: int; status, binaryPath: string): bool =
  try:
    db.exec(sql"UPDATE agents SET status = ?, binary_path = ? WHERE id = ?", status, binaryPath, $id)
    return true
  except DbError:
    return false

# ─── Missions CRUD ───
proc createMission*(db: DbConn; title, objective, context, priority, recurrence: string;
                    intervalMinutes: int; tags, agentsJson: string): int =
  try:
    result = int(db.insertID(sql"""INSERT INTO missions
      (title, objective, context, status, priority, recurrence, interval_minutes, tags, template_id, notes, paused, history_json, steps_json, completion_ratio, agents_json, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
      title, objective, context, "Idle", priority, recurrence, intervalMinutes, tags, "", "Created", 0, "[]", "[]", 0.0, agentsJson, epochTime()))
  except DbError:
    result = 0

proc createMissionFromTemplate*(db: DbConn; templateId, title, objective, context, tags, agentsJson: string): int =
  try:
    result = int(db.insertID(sql"""INSERT INTO missions
      (title, objective, context, status, priority, recurrence, interval_minutes, tags, template_id, notes, paused, history_json, steps_json, completion_ratio, agents_json, created_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)""",
      title, objective, context, "Idle", "mpNormal", "mrOnce", 0, tags, templateId, "Created from template", 0, "[]", "[]", 0.0, agentsJson, epochTime()))
  except DbError:
    result = 0

proc listMissions*(db: DbConn): seq[Mission] =
  for row in db.fastRows(sql"""SELECT id, title, objective, context, status, priority, recurrence, interval_minutes, tags, template_id, notes, paused, history_json, steps_json, completion_ratio, agents_json, created_at FROM missions ORDER BY created_at DESC"""):
    result.add(Mission(
      id: row[0].parseInt(), title: row[1], objective: row[2], context: row[3],
      status: row[4], priority: row[5], recurrence: row[6], intervalMinutes: row[7].parseInt(),
      tags: row[8], templateId: row[9], notes: row[10], paused: row[11].parseInt(),
      historyJson: row[12], stepsJson: row[13], completionRatio: row[14].parseFloat(),
      agentsJson: row[15], createdAt: row[16].parseFloat()
    ))

proc getMissionById*(db: DbConn; id: int): Mission =
  let row = db.getRow(sql"""SELECT id, title, objective, context, status, priority, recurrence, interval_minutes, tags, template_id, notes, paused, history_json, steps_json, completion_ratio, agents_json, created_at FROM missions WHERE id = ?""", $id)
  if row[0].len == 0: return Mission()
  result = Mission(
    id: row[0].parseInt(), title: row[1], objective: row[2], context: row[3],
    status: row[4], priority: row[5], recurrence: row[6], intervalMinutes: row[7].parseInt(),
    tags: row[8], templateId: row[9], notes: row[10], paused: row[11].parseInt(),
    historyJson: row[12], stepsJson: row[13], completionRatio: row[14].parseFloat(),
    agentsJson: row[15], createdAt: row[16].parseFloat()
  )

proc updateMissionStatus*(db: DbConn; id: int; status, notes: string): bool =
  try:
    db.exec(sql"UPDATE missions SET status = ?, notes = ? WHERE id = ?", status, notes, $id)
    return true
  except DbError:
    return false

proc updateMissionPaused*(db: DbConn; id: int; paused: int; status, notes: string): bool =
  try:
    db.exec(sql"UPDATE missions SET paused = ?, status = ?, notes = ? WHERE id = ?", paused, status, notes, $id)
    return true
  except DbError:
    return false

proc updateMissionHistory*(db: DbConn; id: int; historyJson, stepsJson: string; completionRatio: float; status, notes: string): bool =
  try:
    db.exec(sql"UPDATE missions SET history_json = ?, steps_json = ?, completion_ratio = ?, status = ?, notes = ? WHERE id = ?",
      historyJson, stepsJson, completionRatio, status, notes, $id)
    return true
  except DbError:
    return false

proc deleteMission*(db: DbConn; id: int): bool =
  try:
    db.exec(sql"DELETE FROM missions WHERE id = ?", $id)
    return true
  except DbError:
    return false

# ─── Builder CRUD ───
proc createBuilderConfig*(db: DbConn; name, sourceCode: string): int =
  try:
    result = int(db.insertID(sql"INSERT INTO builder_configs (name, source_code, binary_path, compile_logs, created_at) VALUES (?, ?, ?, ?, ?)",
      name, sourceCode, "", "", epochTime()))
  except DbError:
    result = 0

proc listBuilderConfigs*(db: DbConn): seq[BuilderConfig] =
  for row in db.fastRows(sql"SELECT id, name, source_code, binary_path, compile_logs, created_at FROM builder_configs ORDER BY created_at DESC"):
    result.add(BuilderConfig(
      id: row[0].parseInt(), name: row[1], sourceCode: row[2],
      binaryPath: row[3], compileLogs: row[4], createdAt: row[5].parseFloat()
    ))

proc getBuilderConfig*(db: DbConn; id: int): BuilderConfig =
  let rows = db.getAllRows(sql"SELECT id, name, source_code, binary_path, compile_logs, created_at FROM builder_configs WHERE id = ?", $id)
  if rows.len > 0:
    let row = rows[0]
    return BuilderConfig(
      id: row[0].parseInt(), name: row[1], sourceCode: row[2],
      binaryPath: row[3], compileLogs: row[4], createdAt: row[5].parseFloat()
    )

proc updateBuilderConfig*(db: DbConn; id: int; sourceCode, binaryPath, compileLogs: string): bool =
  try:
    db.exec(sql"UPDATE builder_configs SET source_code = ?, binary_path = ?, compile_logs = ? WHERE id = ?",
      sourceCode, binaryPath, compileLogs, $id)
    return true
  except DbError:
    return false

# ─── Notebooks ───
type
  Notebook* = object
    id*: int
    title*: string
    cellsJson*: string
    ownerId*: int
    createdAt*: float
    updatedAt*: float

proc initNotebooksTable*(db: DbConn) =
  db.exec(sql"""CREATE TABLE IF NOT EXISTS notebooks (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      cells_json TEXT,
      owner_id INTEGER NOT NULL,
      created_at REAL,
      updated_at REAL
    )""")

proc createNotebook*(db: DbConn; title: string; cellsJson: string; ownerId: int): int =
  try:
    result = int(db.insertID(sql"INSERT INTO notebooks (title, cells_json, owner_id, created_at, updated_at) VALUES (?, ?, ?, ?, ?)",
      title, cellsJson, ownerId, epochTime(), epochTime()))
  except DbError:
    result = 0

proc listNotebooks*(db: DbConn; ownerId: int): seq[Notebook] =
  for row in db.fastRows(sql"SELECT id, title, cells_json, owner_id, created_at, updated_at FROM notebooks WHERE owner_id = ? ORDER BY updated_at DESC", $ownerId):
    result.add(Notebook(
      id: row[0].parseInt(), title: row[1], cellsJson: row[2],
      ownerId: row[3].parseInt(), createdAt: row[4].parseFloat(), updatedAt: row[5].parseFloat()
    ))

proc getNotebookById*(db: DbConn; id: int): Notebook =
  let row = db.getRow(sql"SELECT id, title, cells_json, owner_id, created_at, updated_at FROM notebooks WHERE id = ?", $id)
  if row[0].len == 0: return Notebook()
  result = Notebook(
    id: row[0].parseInt(), title: row[1], cellsJson: row[2],
    ownerId: row[3].parseInt(), createdAt: row[4].parseFloat(), updatedAt: row[5].parseFloat()
  )

proc updateNotebook*(db: DbConn; id: int; title, cellsJson: string): bool =
  try:
    db.exec(sql"UPDATE notebooks SET title = ?, cells_json = ?, updated_at = ? WHERE id = ?",
      title, cellsJson, epochTime(), $id)
    return true
  except DbError:
    return false

proc deleteNotebook*(db: DbConn; id: int): bool =
  try:
    db.exec(sql"DELETE FROM notebooks WHERE id = ?", $id)
    return true
  except DbError:
    return false

# ─── Journal Entries ───
type
  JournalEntry* = object
    id*: int
    userId*: int
    category*: string
    title*: string
    content*: string
    mood*: int
    energy*: int
    createdAt*: float

proc initJournalTable*(db: DbConn) =
  db.exec(sql"""CREATE TABLE IF NOT EXISTS journal_entries (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      user_id INTEGER NOT NULL,
      category TEXT NOT NULL DEFAULT 'observation',
      title TEXT,
      content TEXT,
      mood INTEGER NOT NULL DEFAULT 0,
      energy INTEGER NOT NULL DEFAULT 0,
      created_at REAL
    )""")

proc createJournalEntry*(db: DbConn; userId: int; category, title, content: string; mood, energy: int): int =
  try:
    result = int(db.insertID(sql"INSERT INTO journal_entries (user_id, category, title, content, mood, energy, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)",
      userId, category, title, content, mood, energy, epochTime()))
  except DbError:
    result = 0

proc listJournalEntries*(db: DbConn; userId: int; limit: int = 100): seq[JournalEntry] =
  for row in db.fastRows(sql"SELECT id, user_id, category, title, content, mood, energy, created_at FROM journal_entries WHERE user_id = ? ORDER BY created_at DESC LIMIT ?", $userId, $limit):
    result.add(JournalEntry(
      id: row[0].parseInt(), userId: row[1].parseInt(), category: row[2], title: row[3],
      content: row[4], mood: row[5].parseInt(), energy: row[6].parseInt(), createdAt: row[7].parseFloat()
    ))

proc getJournalEntryById*(db: DbConn; id: int): JournalEntry =
  let row = db.getRow(sql"SELECT id, user_id, category, title, content, mood, energy, created_at FROM journal_entries WHERE id = ?", $id)
  if row[0].len == 0: return JournalEntry()
  result = JournalEntry(
    id: row[0].parseInt(), userId: row[1].parseInt(), category: row[2], title: row[3],
    content: row[4], mood: row[5].parseInt(), energy: row[6].parseInt(), createdAt: row[7].parseFloat()
  )

proc deleteJournalEntry*(db: DbConn; id: int): bool =
  try:
    db.exec(sql"DELETE FROM journal_entries WHERE id = ?", $id)
    return true
  except DbError:
    return false

# ─── Mind Maps ───
type
  MindMap* = object
    id*: int
    title*: string
    nodesJson*: string
    edgesJson*: string
    ownerId*: int
    workspaceId*: int
    createdAt*: float
    updatedAt*: float

proc initMindMapsTable*(db: DbConn) =
  db.exec(sql"""CREATE TABLE IF NOT EXISTS mindmaps (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      nodes_json TEXT,
      edges_json TEXT,
      owner_id INTEGER NOT NULL,
      workspace_id INTEGER NOT NULL DEFAULT 0,
      created_at REAL,
      updated_at REAL
    )""")

proc createMindMap*(db: DbConn; title: string; nodesJson, edgesJson: string; ownerId, workspaceId: int): int =
  try:
    result = int(db.insertID(sql"INSERT INTO mindmaps (title, nodes_json, edges_json, owner_id, workspace_id, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)",
      title, nodesJson, edgesJson, ownerId, workspaceId, epochTime(), epochTime()))
  except DbError:
    result = 0

proc listMindMaps*(db: DbConn; ownerId: int): seq[MindMap] =
  for row in db.fastRows(sql"SELECT id, title, nodes_json, edges_json, owner_id, workspace_id, created_at, updated_at FROM mindmaps WHERE owner_id = ? ORDER BY updated_at DESC", $ownerId):
    result.add(MindMap(
      id: row[0].parseInt(), title: row[1], nodesJson: row[2], edgesJson: row[3],
      ownerId: row[4].parseInt(), workspaceId: row[5].parseInt(), createdAt: row[6].parseFloat(), updatedAt: row[7].parseFloat()
    ))

proc getMindMapById*(db: DbConn; id: int): MindMap =
  let row = db.getRow(sql"SELECT id, title, nodes_json, edges_json, owner_id, workspace_id, created_at, updated_at FROM mindmaps WHERE id = ?", $id)
  if row[0].len == 0: return MindMap()
  result = MindMap(
    id: row[0].parseInt(), title: row[1], nodesJson: row[2], edgesJson: row[3],
    ownerId: row[4].parseInt(), workspaceId: row[5].parseInt(), createdAt: row[6].parseFloat(), updatedAt: row[7].parseFloat()
  )

proc updateMindMap*(db: DbConn; id: int; title, nodesJson, edgesJson: string): bool =
  try:
    db.exec(sql"UPDATE mindmaps SET title = ?, nodes_json = ?, edges_json = ?, updated_at = ? WHERE id = ?",
      title, nodesJson, edgesJson, epochTime(), $id)
    return true
  except DbError:
    return false

proc deleteMindMap*(db: DbConn; id: int): bool =
  try:
    db.exec(sql"DELETE FROM mindmaps WHERE id = ?", $id)
    return true
  except DbError:
    return false

# ─── Workspaces ───
type
  Workspace* = object
    id*: int
    name*: string
    description*: string
    ownerId*: int
    createdAt*: float

  WorkspaceMember* = object
    id*: int
    workspaceId*: int
    userId*: int
    role*: string
    joinedAt*: float

  Page* = object
    id*: int
    workspaceId*: int
    title*: string
    pageType*: string  ## 'doc' | 'mindmap' | 'notebook'
    contentJson*: string
    createdAt*: float
    updatedAt*: float

  PageShare* = object
    id*: int
    pageId*: int
    token*: string
    permission*: string  ## 'read' | 'write'
    createdAt*: float

proc initWorkspacesTable*(db: DbConn) =
  db.exec(sql"""CREATE TABLE IF NOT EXISTS workspaces (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      slug TEXT,
      description TEXT,
      owner_id INTEGER NOT NULL,
      created_at REAL
    )""")
  try:
    db.exec(sql"ALTER TABLE workspaces ADD COLUMN slug TEXT")
  except DbError: discard
  # Migrate old workspace_members tables that lack the 'id' column
  let hasIdCol = db.getRow(sql"SELECT COUNT(*) FROM pragma_table_info('workspace_members') WHERE name = 'id'")
  if hasIdCol[0].len > 0 and hasIdCol[0].parseInt() == 0:
    # Old schema without 'id' column — recreate table preserving data
    db.exec(sql"ALTER TABLE workspace_members RENAME TO workspace_members_old")
    db.exec(sql"""CREATE TABLE workspace_members (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workspace_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        role TEXT NOT NULL DEFAULT 'member',
        joined_at REAL,
        UNIQUE(workspace_id, user_id)
      )""")
    db.exec(sql"""INSERT INTO workspace_members (workspace_id, user_id, role, joined_at)
      SELECT workspace_id, user_id, role, joined_at FROM workspace_members_old""")
    db.exec(sql"DROP TABLE workspace_members_old")
  db.exec(sql"""CREATE TABLE IF NOT EXISTS workspace_members (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      workspace_id INTEGER NOT NULL,
      user_id INTEGER NOT NULL,
      role TEXT NOT NULL DEFAULT 'member',
      joined_at REAL,
      UNIQUE(workspace_id, user_id)
    )""")
  # Migrate old pages tables that have extra columns (slug, owner_id, is_public)
  let pagesHasSlug = db.getRow(sql"SELECT COUNT(*) FROM pragma_table_info('pages') WHERE name = 'slug'")
  if pagesHasSlug[0].len > 0 and pagesHasSlug[0].parseInt() > 0:
    db.exec(sql"ALTER TABLE pages RENAME TO pages_old")
    db.exec(sql"""CREATE TABLE pages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        workspace_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        page_type TEXT NOT NULL DEFAULT 'doc',
        content_json TEXT,
        created_at REAL,
        updated_at REAL
      )""")
    db.exec(sql"""INSERT INTO pages (id, workspace_id, title, page_type, content_json, created_at, updated_at)
      SELECT id, workspace_id, title, page_type, content_json, created_at, updated_at FROM pages_old""")
    db.exec(sql"DROP TABLE pages_old")
  db.exec(sql"""CREATE TABLE IF NOT EXISTS pages (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      workspace_id INTEGER NOT NULL,
      title TEXT NOT NULL,
      page_type TEXT NOT NULL DEFAULT 'doc',
      content_json TEXT,
      created_at REAL,
      updated_at REAL
    )""")
  db.exec(sql"""CREATE TABLE IF NOT EXISTS page_shares (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      page_id INTEGER NOT NULL,
      token TEXT UNIQUE NOT NULL,
      permission TEXT NOT NULL DEFAULT 'read',
      created_at REAL
    )""")

proc createWorkspace*(db: DbConn; name, description: string; ownerId: int): int =
  try:
    let slug = name.toLowerAscii().replace(" ", "-")
    result = int(db.insertID(sql"INSERT INTO workspaces (name, slug, description, owner_id, created_at) VALUES (?, ?, ?, ?, ?)",
      name, slug, description, ownerId, epochTime()))
  except DbError:
    result = 0

proc listWorkspaces*(db: DbConn; userId: int): seq[Workspace] =
  for row in db.fastRows(sql"""SELECT w.id, w.name, w.description, w.owner_id, w.created_at
    FROM workspaces w
    LEFT JOIN workspace_members m ON w.id = m.workspace_id
    WHERE w.owner_id = ? OR m.user_id = ?
    GROUP BY w.id
    ORDER BY w.created_at DESC""", $userId, $userId):
    result.add(Workspace(
      id: row[0].parseInt(), name: row[1], description: row[2], ownerId: row[3].parseInt(), createdAt: row[4].parseFloat()
    ))

proc getWorkspaceById*(db: DbConn; id: int): Workspace =
  let row = db.getRow(sql"SELECT id, name, description, owner_id, created_at FROM workspaces WHERE id = ?", $id)
  if row[0].len == 0: return Workspace()
  result = Workspace(
    id: row[0].parseInt(), name: row[1], description: row[2], ownerId: row[3].parseInt(), createdAt: row[4].parseFloat()
  )

proc updateWorkspace*(db: DbConn; id: int; name, description: string): bool =
  try:
    db.exec(sql"UPDATE workspaces SET name = ?, description = ? WHERE id = ?", name, description, $id)
    return true
  except DbError:
    return false

proc deleteWorkspace*(db: DbConn; id: int): bool =
  try:
    db.exec(sql"DELETE FROM pages WHERE workspace_id = ?", $id)
    db.exec(sql"DELETE FROM workspace_members WHERE workspace_id = ?", $id)
    db.exec(sql"DELETE FROM workspaces WHERE id = ?", $id)
    return true
  except DbError:
    return false

proc addWorkspaceMember*(db: DbConn; workspaceId, userId: int; role: string): bool =
  try:
    db.exec(sql"INSERT INTO workspace_members (workspace_id, user_id, role, joined_at) VALUES (?, ?, ?, ?)",
      workspaceId, userId, role, epochTime())
    return true
  except DbError:
    return false

proc listWorkspaceMembers*(db: DbConn; workspaceId: int): seq[WorkspaceMember] =
  for row in db.fastRows(sql"SELECT id, workspace_id, user_id, role, joined_at FROM workspace_members WHERE workspace_id = ?", $workspaceId):
    result.add(WorkspaceMember(
      id: row[0].parseInt(), workspaceId: row[1].parseInt(), userId: row[2].parseInt(), role: row[3], joinedAt: row[4].parseFloat()
    ))

proc removeWorkspaceMember*(db: DbConn; workspaceId, userId: int): bool =
  try:
    db.exec(sql"DELETE FROM workspace_members WHERE workspace_id = ? AND user_id = ?", workspaceId, userId)
    return true
  except DbError:
    return false

proc createPage*(db: DbConn; workspaceId: int; title, pageType, contentJson: string): int =
  try:
    result = int(db.insertID(sql"INSERT INTO pages (workspace_id, title, page_type, content_json, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)",
      workspaceId, title, pageType, contentJson, epochTime(), epochTime()))
  except DbError:
    result = 0

proc listPages*(db: DbConn; workspaceId: int): seq[Page] =
  for row in db.fastRows(sql"SELECT id, workspace_id, title, page_type, content_json, created_at, updated_at FROM pages WHERE workspace_id = ? ORDER BY created_at DESC", $workspaceId):
    result.add(Page(
      id: row[0].parseInt(), workspaceId: row[1].parseInt(), title: row[2], pageType: row[3],
      contentJson: row[4], createdAt: row[5].parseFloat(), updatedAt: row[6].parseFloat()
    ))

proc getPageById*(db: DbConn; id: int): Page =
  let row = db.getRow(sql"SELECT id, workspace_id, title, page_type, content_json, created_at, updated_at FROM pages WHERE id = ?", $id)
  if row[0].len == 0: return Page()
  result = Page(
    id: row[0].parseInt(), workspaceId: row[1].parseInt(), title: row[2], pageType: row[3],
    contentJson: row[4], createdAt: row[5].parseFloat(), updatedAt: row[6].parseFloat()
  )

proc updatePage*(db: DbConn; id: int; title, contentJson: string): bool =
  try:
    db.exec(sql"UPDATE pages SET title = ?, content_json = ?, updated_at = ? WHERE id = ?",
      title, contentJson, epochTime(), $id)
    return true
  except DbError:
    return false

proc deletePage*(db: DbConn; id: int): bool =
  try:
    db.exec(sql"DELETE FROM pages WHERE id = ?", $id)
    return true
  except DbError:
    return false

proc createPageShare*(db: DbConn; pageId: int; token, permission: string): bool =
  try:
    db.exec(sql"INSERT INTO page_shares (page_id, token, permission, created_at) VALUES (?, ?, ?, ?)",
      pageId, token, permission, epochTime())
    return true
  except DbError:
    return false

proc getPageShareByToken*(db: DbConn; token: string): PageShare =
  let row = db.getRow(sql"SELECT id, page_id, token, permission, created_at FROM page_shares WHERE token = ?", token)
  if row[0].len == 0: return PageShare()
  result = PageShare(
    id: row[0].parseInt(), pageId: row[1].parseInt(), token: row[2],
    permission: row[3], createdAt: row[4].parseFloat()
  )

proc listPageShares*(db: DbConn; pageId: int): seq[PageShare] =
  for row in db.fastRows(sql"SELECT id, page_id, token, permission, created_at FROM page_shares WHERE page_id = ? ORDER BY created_at DESC", $pageId):
    result.add(PageShare(
      id: row[0].parseInt(), pageId: row[1].parseInt(), token: row[2],
      permission: row[3], createdAt: row[4].parseFloat()
    ))

proc deletePageShare*(db: DbConn; shareId: int): bool =
  try:
    db.exec(sql"DELETE FROM page_shares WHERE id = ?", $shareId)
    return true
  except DbError:
    return false

proc getUserWorkspaceRole*(db: DbConn; workspaceId, userId: int): string =
  ## Returns 'owner', 'editor', 'viewer', or '' if not a member.
  let row = db.getRow(sql"SELECT role FROM workspace_members WHERE workspace_id = ? AND user_id = ?", workspaceId, userId)
  if row[0].len > 0: return row[0]
  let w = getWorkspaceById(db, workspaceId)
  if w.ownerId == userId: return "owner"
  return ""

proc canWritePage*(db: DbConn; pageId, userId: int): bool =
  let p = getPageById(db, pageId)
  if p.id == 0: return false
  let role = getUserWorkspaceRole(db, p.workspaceId, userId)
  return role == "owner" or role == "editor"

proc canReadPage*(db: DbConn; pageId, userId: int): bool =
  let p = getPageById(db, pageId)
  if p.id == 0: return false
  let role = getUserWorkspaceRole(db, p.workspaceId, userId)
  return role.len > 0
