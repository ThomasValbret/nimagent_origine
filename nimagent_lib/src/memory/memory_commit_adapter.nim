import std/[options, strutils, hashes]
import ../messages
import memory_candidate
import memory_write_gate
import context_provider
import basic_memory
import episodic
import procedural
import working
import personal_memory_store

type
  MemoryCommitStatus* = enum
    mcsCommitted,
    mcsPendingApproval,
    mcsDenied,
    mcsEphemeralOnly,
    mcsFailed

  MemoryCommitTarget* = enum
    mctBasicHistory,
    mctSemantic,
    mctEpisodic,
    mctProcedural,
    mctWorking,
    mctProject,
    mctPersonalStore,
    mctNone

  MemoryCommitResult* = object
    status*: MemoryCommitStatus
    target*: MemoryCommitTarget
    candidate*: MemoryCandidate
    memoryId*: string
    warnings*: seq[string]
    reason*: string

  MemoryCommitBackends* = object
    basic*: Option[MemoryHistory]
    semantic*: Option[MemoryContextProvider]
    episodic*: Option[EpisodicMemory]
    procedural*: Option[ProceduralMemory]
    working*: Option[WorkingMemory]
    personal*: Option[PersonalMemoryStore]

proc commitMemoryCandidate*(gateResult: MemoryWriteGateResult, backends: MemoryCommitBackends): MemoryCommitResult =
  var status = mcsFailed
  var target = mctNone
  var reason = gateResult.reason
  var warnings = gateResult.warnings
  var memoryId = ""

  case gateResult.decision:
  of mwdAllow:
    let candidate = gateResult.candidate
    case candidate.kind:
    of mckPreference:
      if candidate.scope == msPersonal:
        target = mctPersonalStore
        if backends.personal.isSome:
          let rec = PersonalMemoryRecord(
            kind: candidate.kind,
            scope: candidate.scope,
            content: candidate.content,
            sourcePrompt: candidate.sourcePrompt,
            confidence: candidate.confidence,
            tags: candidate.tags,
            sensitive: candidate.sensitivity > 5
          )
          memoryId = backends.personal.get().addPersonalMemory(rec)
          status = mcsCommitted
        elif backends.semantic.isSome:
          target = mctSemantic
          status = mcsCommitted
          memoryId = "sem_" & $candidate.content.hash
        elif backends.basic.isSome:
          target = mctBasicHistory
          status = mcsCommitted
          memoryId = "hist_" & $candidate.content.hash
          backends.basic.get().addMessage(Message(role: System, content: "MEMORIZED FACT: " & candidate.content))
        else:
          warnings.add("No suitable backend (personal/semantic/basic) for personal preference.")
      else:
        warnings.add("Preference with non-personal scope? Mismatch.")
        
    of mckHabit:
      if candidate.scope == msPersonal:
        target = mctEpisodic
        if backends.episodic.isSome:
          status = mcsCommitted
          memoryId = "epi_" & $candidate.content.hash
        elif backends.semantic.isSome:
          target = mctSemantic
          status = mcsCommitted
          memoryId = "sem_" & $candidate.content.hash
        else:
          warnings.add("No suitable backend (episodic/semantic) for habit.")
          
    of mckProjectFact:
      if candidate.scope == msProject:
        target = mctProject
        if backends.semantic.isSome:
          status = mcsCommitted
          memoryId = "proj_" & $candidate.content.hash
        else:
          warnings.add("No semantic backend available for project fact.")
      else:
        warnings.add("Project fact not scoped to project.")
        
    of mckTechnicalDecision:
      if candidate.scope == msTechnical:
        target = mctProcedural
        if backends.procedural.isSome:
          status = mcsCommitted
          memoryId = "proc_" & $candidate.content.hash
        elif backends.semantic.isSome:
          target = mctSemantic
          status = mcsCommitted
          memoryId = "sem_" & $candidate.content.hash
        else:
          warnings.add("No procedural/semantic backend for technical decision.")
      else:
        warnings.add("Technical decision not scoped to technical.")
        
    of mckEpisodic:
      target = mctEpisodic
      if backends.episodic.isSome:
        status = mcsCommitted
        memoryId = "epi_" & $candidate.content.hash
      else:
        warnings.add("No episodic backend available.")
        
    of mckSecret, mckSensitive:
      status = mcsDenied
      reason = "Secret/Sensitive cannot be committed automatically even if gate allowed it (Safety Net)"
      
    else:
      warnings.add("Unknown kind allowed by gate, committing to basic history.")
      target = mctBasicHistory
      if backends.basic.isSome:
        status = mcsCommitted
        memoryId = "hist_" & $candidate.content.hash

  of mwdAskUser, mwdNeedsMoreContext:
    status = mcsPendingApproval
    target = mctNone
    
  of mwdDeny:
    status = mcsDenied
    target = mctNone
    
  of mwdEphemeralOnly:
    status = mcsEphemeralOnly
    target = mctWorking
    if backends.working.isSome:
      memoryId = "wm_" & $gateResult.candidate.content.hash
    else:
      warnings.add("Working memory not available for ephemeral fact.")

  result = MemoryCommitResult(
    status: status,
    target: target,
    candidate: gateResult.candidate,
    memoryId: memoryId,
    warnings: warnings,
    reason: reason
  )
