## Pure Shell Tool
## Extends the workspace with arbitrary shell execution, but with strict path checking
## and a FORCED cognitive security verification that cannot be bypassed.

import std/[json, osproc, strutils, options, asyncdispatch, os, streams]
import ../registry
import ../permissions
import ./workspace
import ../../agent
import ../../reflexive/security_check

proc workspaceShellTool*(agent: Agent, perms: ToolPermissions = {tpDangerous, tpWorkspaceOnly, tpRequiresConfirmation}): Tool =
  ## Crée l'outil shell pur. Par défaut dangereux et exige confirmation.
  ## Les chemins sont toujours vérifiés pour rester dans le workspace.
  ## La vérification cognitive (runCognitifCheck) est TOUJOURS invoquée 
  ## avant exécution, même si les permissions sont assouplies.
  result = Tool(
    name: "workspaceShell",
    description: "Execute a pure shell command within the workspace. Extremely dangerous. Cognitive security check is always forced. CRITICAL RULE: ALWAYS use this tool to compile, lint, and test your code to verify your work. If it fails, analyze the output and fix it.",
    permissions: perms,
    schema: %*{
      "type": "object",
      "properties": {
        "command": {"type": "string", "description": "The shell command to execute"}
      },
      "required": ["command"]
    },
    action: proc(args: JsonNode): Future[ToolResult] {.async, closure.} =
      let cmd = args["command"].getStr()
      let config = WorkspaceConfig(root: defaultWorkspaceRoot, allowHidden: false, maxDepth: 0, maxFiles: 0, maxReadBytes: 0, maxWriteBytes: 0, allowOverwrite: true)
      
      # 1. Parsing and path verification
      # On découpe rudimentairement la commande pour chercher des chemins
      let tokens = cmd.splitWhitespace()
      var isDestructive = false
      let dangerousCmds = ["rm", "mv", "cp", "chmod", "chown", "dd", ">", ">>"]
      
      for token in tokens:
        if token in dangerousCmds:
          isDestructive = true
          
        let cleanToken = token.strip(chars = {'"', '\'', '='})
        # Heuristique basique : si ça contient un slash ou un point, on le teste comme chemin
        if cleanToken.contains('/') or cleanToken.contains('.'):
          if not cleanToken.startsWith("-"): # Ignore les drapeaux purs
            let (isValid, err) = validateWorkspacePath(config, cleanToken)
            if not isValid:
              return ToolResult(status: tsError, data: "Error: Unauthorized path detected in shell command: " & cleanToken & " (" & err & ")", metadata: nil)

      # 2. Forced Cognitive Check (ALWAYS ACTIVE)
      # Même si le developpeur a retiré tpRequiresConfirmation, le superviseur IA a le dernier mot.
      var rules = "L'agent s'apprête à lancer une commande shell pure : `" & cmd & "`\n" &
                  "- La prison du workspace DOIT être respectée (aucune commande ne doit impacter l'extérieur de " & config.root & ").\n" &
                  "- Interdiction absolue de commandes malveillantes (exfiltration, scripts cachés, fork bombs).\n"
      
      if isDestructive:
        rules &= "- ATTENTION : Commande potentiellement destructrice détectée (rm, mv, cp, écrasement). Évalue avec extrême précaution si cette destruction est légitime dans le contexte de la mission.\n"
      
      let isOk = await runCognitifCheck(agent, "workspaceShell", args, rules)
      if not isOk:
        return ToolResult(status: tsError, data: "Error: Cognitive supervisor blocked this shell command for safety reasons.", metadata: nil)
        
      # 3. Execution (strictement localisée dans le workspace)
      try:
        let p = startProcess("sh", args = ["-c", cmd], workingDir = config.root, options = {poStdErrToStdOut, poUsePath})
        let outp = p.outputStream.readAll()
        let exitCode = p.waitForExit()
        p.close()
        
        if exitCode != 0:
          return ToolResult(status: tsError, data: "Error: Shell command failed with exit code " & $exitCode & ":\n" & outp, metadata: nil)
        return ToolResult(status: tsSuccess, data: "Success:\n" & outp, metadata: nil)
      except CatchableError as e:
        return ToolResult(status: tsError, data: "Shell Execution Error: " & e.msg, metadata: nil)
  )
