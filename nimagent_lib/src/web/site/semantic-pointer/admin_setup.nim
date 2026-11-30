
## admin_setup.nim — CLI tool to create the first admin user

import std/[os, strutils, parseopt]
import ./spdb

proc showHelp() =
  echo """
semantic-pointer admin_setup — First admin user creation

Usage:
  ./admin_setup create-admin --username NAME --password PASS [--role admin]
  ./admin_setup --help

Options:
  --username, -u    Admin username (required)
  --password, -p    Admin password (required)
  --role, -r        Role: admin or user (default: admin)
  --db, -d          Database path (default: /tmp/semantic-pointer.db)

Examples:
  ./admin_setup create-admin -u admin -p secret
  ./admin_setup create-admin --username root --password changeme --role admin
"""

proc doCreateAdmin(dbPath, username, password, role: string) =
  let db = initDb(dbPath)
  if countUsers(db) > 0:
    echo "[WARN] Database already has users. This creates an additional admin."
  if registerUser(db, username, password, role, "active"):
    echo "[OK] User '", username, "' created with role '", role, "'."
  else:
    echo "[ERROR] Could not create user '", username, "'. Username may already exist."

case paramCount():
of 0:
  showHelp()
else:
  var cmd = ""
  var username = ""
  var password = ""
  var role = "admin"
  var dbPath = getEnv("DB_PATH", "/tmp/semantic-pointer.db")

  for kind, key, val in getOpt():
    case kind:
    of cmdArgument:
      if cmd.len == 0: cmd = key
    of cmdLongOption, cmdShortOption:
      case key:
      of "help", "h": showHelp(); quit(0)
      of "username", "u": username = val
      of "password", "p": password = val
      of "role", "r": role = val
      of "db", "d": dbPath = val
    else: discard

  if cmd == "create-admin":
    if username.len == 0 or password.len == 0:
      echo "[ERROR] --username and --password are required."
      quit(1)
    doCreateAdmin(dbPath, username, password, role)
  else:
    showHelp()
