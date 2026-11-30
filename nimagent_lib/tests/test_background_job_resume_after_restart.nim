import std/[unittest, os, asyncdispatch]
import ../src/assistant/[assistant_session_manager, assistant_config, assistant_mode_executor, background_jobs, background_job_store, background_job_persistence, background_job_executor]

suite "Passe 104 - Background Job Resume After Restart":
  setup:
    let testDir = getCurrentDir() / ".nimagent_test_resume"
    createDir(testDir)
    createDir(testDir / "sessions")
    
  teardown:
    removeDir(getCurrentDir() / ".nimagent_test_resume")

  test "test_restore_does_not_auto_start_job":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = getCurrentDir() / ".nimagent_test_resume/project"
    let deps = AssistantExecutionDeps()
    
    var sm1 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_resume/sessions")
    let sId = sm1.createSession("test-resume-session")
    discard sm1.setActiveSession(sId)
    
    # Create queued job
    let job = sm1.jobStore.enqueueJob(bjkProjectRescan, sId, 100)
    
    # Save session
    sm1.saveSession(sId)
    
    # Simulate restart
    var sm2 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_resume/sessions")
    discard sm2.setActiveSession(sId)
    
    let restoredJob = sm2.jobStore.getJob(job.id)
    check restoredJob.status == bjsQueued
    # Auto start should NOT happen, status should remain queued
    check restoredJob.id == job.id
    
  test "test_restore_running_as_interrupted_full_flow":
    var config = getDefaultAssistantConfig()
    config.workspaceRoot = getCurrentDir() / ".nimagent_test_resume/project"
    let deps = AssistantExecutionDeps()
    
    var sm1 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_resume/sessions")
    let sId = sm1.createSession("test-resume-session2")
    discard sm1.setActiveSession(sId)
    
    let job = sm1.jobStore.enqueueJob(bjkProjectRescan, sId, 100)
    var runningJob = sm1.jobStore.getJob(job.id)
    runningJob.status = bjsRunning
    sm1.jobStore.updateJob(runningJob)
    
    sm1.saveSession(sId)
    
    var sm2 = newAssistantSessionManager(deps, config, getCurrentDir() / ".nimagent_test_resume/sessions")
    discard sm2.setActiveSession(sId)
    
    let restoredJob = sm2.jobStore.getJob(job.id)
    check restoredJob.status == bjsInterrupted
