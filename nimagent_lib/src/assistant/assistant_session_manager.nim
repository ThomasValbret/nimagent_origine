import std/[tables, random, strutils, options, times, os, sequtils]
import assistant_daemon, assistant_config, assistant_mode_executor, session_store, background_jobs, background_job_store, background_job_persistence

import background_job_store

type
  AssistantSessionManager* = ref object
    sessions*: Table[string, AssistantDaemon]
    activeSessionId*: string
    deps*: AssistantExecutionDeps
    config*: AssistantLocalConfig
    store*: SessionStore
    jobStore*: BackgroundJobStore

proc saveSession*(m: AssistantSessionManager, id: string) =
  if m.sessions.hasKey(id):
    m.store.saveSession(m.sessions[id], id)
    saveBackgroundJobsForSession(m.jobStore, id, m.store.rootPath / (id & "_jobs.json"))

proc createSession*(m: AssistantSessionManager, name: string = ""): string =
  let id = if name.len > 0: name else: "sess_" & $rand(1000..9999)
  m.sessions[id] = newAssistantDaemon(m.deps, m.config)
  m.saveSession(id)
  return id

proc newAssistantSessionManager*(deps: AssistantExecutionDeps, config: AssistantLocalConfig, storePath: string = ".nimagent/sessions"): AssistantSessionManager =
  randomize()
  let store = loadSessionStore(storePath)
  result = AssistantSessionManager(
    sessions: initTable[string, AssistantDaemon](),
    deps: deps,
    config: config,
    store: store,
    jobStore: newBackgroundJobStore()
  )
  
  if store.sessions.len > 0:
    for k, record in store.sessions:
      let daemon = store.restoreSession(k, deps, config)
      if daemon != nil:
        result.sessions[k] = daemon
      loadBackgroundJobsForSession(result.jobStore, k, store.rootPath / (k & "_jobs.json"))
    result.activeSessionId = store.sessions.keys.toSeq[0]
  else:
    let initialId = "sess_" & $rand(1000..9999)
    discard result.createSession(initialId)
    result.activeSessionId = initialId

proc getActiveDaemon*(m: AssistantSessionManager): AssistantDaemon =
  if m.sessions.hasKey(m.activeSessionId):
    return m.sessions[m.activeSessionId]
  # Fallback to the first one if somehow the active one is lost
  for v in m.sessions.values:
    return v
  return nil

proc setActiveSession*(m: AssistantSessionManager, id: string): bool =
  if m.sessions.hasKey(id):
    m.activeSessionId = id
    return true
  return false

proc listSessions*(m: AssistantSessionManager): seq[string] =
  var res: seq[string] = @[]
  for k in m.sessions.keys:
    res.add(k)
  return res
