#!/bin/bash
# Script de lancement pour l'Assistant REPL

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "Compilant l'assistant daemon..."
cd "$ROOT_DIR" || exit 1
nim c -d:release exemples/assistant_daemon_cli.nim

if [ $? -eq 0 ]; then
    echo "Démarrage de l'Assistant REPL..."
    ./exemples/assistant_daemon_cli
else
    echo "Erreur lors de la compilation."
    exit 1
fi
