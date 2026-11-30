import unittest
import ../src/assistant/[background_jobs]

suite "Passe 106 - Background Jobs UI State Rules":
  test "test_all_creatable_kinds_are_safe":
    check isSafeJob(bjkProjectRescan)
    check isSafeJob(bjkInvalidateStaleViews)
    check isSafeJob(bjkBuildProjectRag)
    check isSafeJob(bjkGenerateArchitectureReport)
    check isSafeJob(bjkExportMissionTrace)

  test "test_permissions_do_not_contain_dangerous_actions":
    for kind in [bjkProjectRescan, bjkInvalidateStaleViews, bjkBuildProjectRag, bjkGenerateArchitectureReport, bjkExportMissionTrace]:
      let perms = getPermissionsForKind(kind)
      # Assert only safe permissions
      for p in perms:
        check p in {bjpReadProject, bjpReadTrace, bjpWriteLocalReport, bjpUseProvider}
