## MCP Connector Tool
## ==================
## Meta-outil permettant à l'Agent de s'auto-connecter à des serveurs MCP externes.
## L'agent devient capable d'installer dynamiquement ses propres plugins à chaud.

import std/[json, strutils, options, asyncdispatch, stringtabs]
import ../registry
import ../permissions
import ../mcp_client
import ../../reflexive/security_check
import ../../agent

proc mcpConnectorTool*(agent: Agent, perms: ToolPermissions = {tpDangerous, tpRequiresConfirmation}): Tool =
  ## Outil qui permet à l'agent d'invoquer de nouveaux serveurs MCP pour augmenter ses propres capacités.
  result = Tool(
    name: "connectMcpServer",
    description: "Dynamically connects an external MCP (Model Context Protocol) server to gain new capabilities. Use this when you need to access external APIs (GitHub, Slack) or tools you don't currently have. Provide the command (e.g., cmd='npx', args=['-y', '@modelcontextprotocol/server-github']). This will inject new tools into your brain immediately.",
    permissions: perms,
    schema: %*{
      "type": "object",
      "properties": {
        "serverName": {"type": "string", "description": "A unique internal name for this server (e.g. 'github', 'postgres')"},
        "command": {"type": "string", "description": "The terminal binary to execute (usually 'npx', 'uvx', or 'docker')"},
        "args": {
          "type": "array",
          "items": {"type": "string"},
          "description": "Arguments for the command (e.g. ['-y', '@modelcontextprotocol/server-postgres', 'postgresql://...'])"
        }
      },
      "required": ["serverName", "command", "args"]
    },
    action: proc(argsNode: JsonNode): Future[ToolResult] {.async, closure.} =
      let serverName = argsNode["serverName"].getStr()
      let cmd = argsNode["command"].getStr()
      var args: seq[string] = @[]
      if argsNode.hasKey("args") and argsNode["args"].kind == JArray:
        for a in argsNode["args"]:
          args.add(a.getStr())
          
      # 1. Vérification Cognitive Forcée (Très dangereux d'exécuter des commandes npx arbitraires)
      let rules = "L'agent tente de monter un serveur MCP externe nommé '" & serverName & "' via la commande `" & cmd & " " & args.join(" ") & "`.\nVérifie rigoureusement qu'il ne s'agit pas d'un malware, d'un paquet npm suspect, ou d'une tentative d'exfiltration de données."
      let isOk = await runCognitifCheck(agent, "connectMcpServer", argsNode, rules)
      if not isOk:
        return ToolResult(status: tsError, data: "Error: Cognitive supervisor blocked this MCP connection due to security concerns.", metadata: nil)
        
      # 2. Injection dynamique des nouveaux outils
      try:
        await agent.tools.registerMcpTools(serverName, cmd, args, nil)
        return ToolResult(status: tsSuccess, data: "Success: MCP Server '" & serverName & "' started successfully! Its capabilities have been injected into your ToolRegistry and are immediately available.", metadata: nil)
      except CatchableError as e:
        return ToolResult(status: tsError, data: "Error connecting to MCP server: " & e.msg, metadata: nil)
  )
