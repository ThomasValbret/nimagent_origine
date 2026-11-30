## Daemonization Utility
## =====================
## Optional background daemonization for nimagent processes.
##
## Compile with `-d:withDaemon` to enable. The agent must call `daemonize()`
## early in its `main` block (before any async or I/O initialization).
##
## Example:
##   import nimagent
##   when defined(withDaemon): daemonize()
##   let agent = newAgent(...)
##   waitFor agent.chatLoop()

when defined(withDaemon) and defined(posix):
  import std/posix

  proc daemonizeImpl() =
    let pid = fork()
    if pid < 0:
      stderr.writeLine("daemonize: fork failed")
      quit(1)
    if pid > 0:
      quit(0)  # parent exits

    if setsid() < 0:
      stderr.writeLine("daemonize: setsid failed")
      quit(1)

    # Second fork to prevent reacquiring terminal
    let pid2 = fork()
    if pid2 < 0:
      stderr.writeLine("daemonize: second fork failed")
      quit(1)
    if pid2 > 0:
      quit(0)

    discard chdir("/")

    # Redirect stdio to /dev/null
    let devNull = open("/dev/null", O_RDWR)
    if devNull >= 0:
      discard dup2(devNull, STDIN_FILENO)
      discard dup2(devNull, STDOUT_FILENO)
      discard dup2(devNull, STDERR_FILENO)
      discard close(devNull)

proc daemonize*() =
  ## Backgrounds the current process.
  ## Parent exits immediately; child continues as session leader.
  when not defined(withDaemon):
    return
  when not defined(posix):
    {.warning: "daemonize() is a no-op on non-POSIX platforms".}
    return
  when defined(withDaemon) and defined(posix):
    daemonizeImpl()
