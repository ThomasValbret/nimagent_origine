import std/[unittest, os]
import ../src/assistant/[project_workspace, project_ingestion]

suite "Passe 69 - Project Ingestion Core Logic":
  
  test "test_project_ingestion_file_kinds":
    check getFileKind("main.nim") == pfkCode
    check getFileKind("config.yaml") == pfkConfig
    check getFileKind("README.md") == pfkDoc
    check getFileKind("test_something.nim") == pfkTest
    check getFileKind("project.nimble") == pfkBuild
    check getFileKind("something.bin") == pfkUnknown
    
  test "test_project_ingestion_path_rules":
    let (allowed1, _) = isPathAllowed(".git/config", false)
    check allowed1 == false
    
    let (allowed2, _) = isPathAllowed(".env", false)
    check allowed2 == false
    
    let (allowed3, _) = isPathAllowed("src/main.nim", false)
    check allowed3 == true
    
    let (allowed4, _) = isPathAllowed("data.db", false)
    check allowed4 == false
    
    let (allowed5, _) = isPathAllowed("docs/README.md", false)
    check allowed5 == true
