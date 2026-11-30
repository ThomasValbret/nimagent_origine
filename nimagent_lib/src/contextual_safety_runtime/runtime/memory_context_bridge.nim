import std/[json, options, strutils, asyncdispatch, hashes, tables]
import ../../agent
import ../core/context_types
import ../../tools/registry
import ../../memory/context_provider
import ./contextual_runtime_hooks
import ../context/context_window

proc installMemorySearchTool*(agent: Agent, state: ContextualRuntimeState, memory: MemoryContextProvider) =
  let schema = %*{
    "type": "object",
    "properties": {
      "query": {"type": "string", "description": "The search query to look up in semantic memory."}
    },
    "required": ["query"]
  }
  
  agent.tools.register(
    Tool(
      name: "ctx_memory_search",
      description: "Search the agent's semantic memory for concepts, facts, or past knowledge. Returns cognitive clues (hypothesis), not canonical source code. DO NOT use this to replace reading actual file sources.",
      schema: schema,
      action: proc(args: JsonNode): Future[ToolResult] {.async.} =
        let query = args{"query"}.getStr("")
        if query == "":
          return ToolResult(status: tsError, data: "Missing query.")
          
        let results = memory.retrieveFacts(query, topK = 3)
        if results.len == 0:
          return ToolResult(status: tsSuccess, data: "No relevant memory found.")
          
        var content = "Memory Search Results (Hypothetical/Non-Canonical):\n"
        for fact in results:
          content &= "- " & fact.label & " (" & fact.category & "): " & fact.content & "\n"
          
        if state.prepared.isSome:
          var p = state.prepared.get()
          var view = ContextView(
            id: "mem_" & $hash(query),
            kind: cvHypothesis,
            lossiness: lsSpeculative,
            isStale: false,
            metadata: {"nonCanonical": "true", "memoryHint": "true"}.toTable,
            content: content,
            provenance: Provenance(
              generatedBy: "memory_context_bridge",
              sources: @[],
              dependsOnViews: @["memory_search"]
            )
          )
          let addRes = p.cw.addView(view)
          state.prepared = some(p)
          
        return ToolResult(status: tsSuccess, data: "Memory search completed. Clues added to context.\n\n=== Content ===\n" & content & "\n=================")
    )
  )
