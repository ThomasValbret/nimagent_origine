<#
.SYNOPSIS
Script de lancement pour l'Assistant REPL sous Windows.
#>

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$RootDir = Split-Path -Parent $ScriptDir

Write-Host "Compilant l'assistant daemon..."
Set-Location -Path $RootDir

nim c -d:release exemples/assistant_daemon_cli.nim

if ($LASTEXITCODE -eq 0) {
    Write-Host "Démarrage de l'Assistant REPL..."
    .\exemples\assistant_daemon_cli.exe
} else {
    Write-Host "Erreur lors de la compilation." -ForegroundColor Red
    exit 1
}
