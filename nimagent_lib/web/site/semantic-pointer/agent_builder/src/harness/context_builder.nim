
import std/[json, strutils]
import ../core/types

type
  ContextBuilder* = ref object
    ## Construit le "champ de vision" minimal de l'agent.
    maxTokens*: int

proc newContextBuilder*(maxTokens: int = 4000): ContextBuilder =
  ContextBuilder(maxTokens: maxTokens)

proc build*(builder: ContextBuilder, 
           query: string, 
           memories: seq[string], 
           files: seq[string]): string =
  ## Assemble le prompt final en priorisant les informations.
  var context = "OBJECTIF ACTUEL: " & query & "\n\n"
  
  if memories.len > 0:
    context.add("SOUVENIRS PERTINENTS:\n")
    for m in memories:
      context.add("- " & m & "\n")
  
  if files.len > 0:
    context.add("\nFICHIERS CONCERNÉS:\n")
    for f in files:
      context.add("- " & f & "\n")
  
  # Ici on pourrait ajouter une logique de troncature pour respecter maxTokens
  return context
