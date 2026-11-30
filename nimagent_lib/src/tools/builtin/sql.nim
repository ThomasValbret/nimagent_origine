## Workspace SQL Tool
## ==================
## Outil natif de base de données permettant de s'affranchir du client MCP
## et de manipuler des bases SQLite directement en Nim.

import std/[json, strutils, options, asyncdispatch, os]
import db_connector/db_sqlite
import ../registry
import ../permissions
import ./workspace
import ../../reflexive/security_check
import ../../agent

proc workspaceSqlTool*(agent: Agent, perms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation}): Tool =
  ## Outil natif (sans dépendance externe MCP) pour requêter des bases SQLite.
  result = Tool(
    name: "workspaceSql",
    description: "Execute a raw SQL query on a SQLite database within the workspace. Does not require MCP. Returns JSON array of rows for SELECT, or success message for writing. Note: to get schema, use SELECT sql FROM sqlite_master WHERE type='table';",
    permissions: perms,
    schema: %*{
      "type": "object",
      "properties": {
        "dbPath": {"type": "string", "description": "Relative path to the .db or .sqlite file in the workspace"},
        "query": {"type": "string", "description": "The complete SQL query to execute"},
        "isWrite": {"type": "boolean", "description": "Must be true if the query modifies data (INSERT, UPDATE, DELETE, CREATE)"}
      },
      "required": ["dbPath", "query", "isWrite"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let dbPathStr = args["dbPath"].getStr()
      let queryStr = args["query"].getStr()
      let isWrite = args["isWrite"].getBool(false)
      
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: false, maxDepth: 0, maxFiles: 0, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: true)
      
      let (isValid, err) = validateWorkspacePath(config, dbPathStr)
      if not isValid:
        return ToolResult(status: tsError, data: "Error: " & err, metadata: nil)

      let absolutePath = config.root / dbPathStr
      
      if not isWrite and not fileExists(absolutePath):
        return ToolResult(status: tsError, data: "Error: Database file not found at " & dbPathStr, metadata: nil)
        
      # Analyse cognitive pour les requêtes destructrices (en plus de l'éventuelle confirmation manuelle)
      if isWrite:
        let rules = "L'agent s'apprête à écrire/modifier une base de données SQLite native.\nRequête: `" & queryStr & "`\nVérifie s'il n'y a pas de destruction abusive de données de l'utilisateur."
        let isOk = await runCognitifCheck(agent, "workspaceSql", args, rules)
        if not isOk:
          return ToolResult(status: tsError, data: "Error: Cognitive supervisor blocked this SQL query for safety reasons.", metadata: nil)
          
      var db: DbConn
      try:
        db = open(absolutePath, "", "", "")
      except CatchableError as e:
        return ToolResult(status: tsError, data: "Error opening DB: " & e.msg, metadata: nil)
        
      defer: db.close()
      
      try:
        if isWrite:
          db.exec(sql(queryStr))
          return ToolResult(status: tsSuccess, data: "Success: Query executed.", metadata: nil)
        else:
          let rows = db.getAllRows(sql(queryStr))
          var resArr = newJArray()
          for r in rows:
            var rowArr = newJArray()
            for col in r:
              rowArr.add(%col)
            resArr.add(rowArr)
          return ToolResult(status: tsSuccess, data: $resArr, metadata: nil)
      except CatchableError as e:
        return ToolResult(status: tsError, data: "SQL Execution Error: " & e.msg, metadata: nil)
  )
