#!/bin/zsh
# Descarga la última versión de Ritmo y la instala en ~/Applications.
set -euo pipefail

REPO=FerchoL19/ritmo

if (( $(sw_vers -productVersion | cut -d. -f1) < 15 )); then
  echo "Ritmo necesita macOS 15 (Sequoia) o más nuevo."
  exit 1
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "Descargando Ritmo…"
curl -fsSL "https://github.com/$REPO/releases/latest/download/Ritmo.zip" -o "$TMP/Ritmo.zip"

osascript -e 'quit app "Ritmo"' 2>/dev/null || true
mkdir -p ~/Applications
rm -rf ~/Applications/Ritmo.app
ditto -x -k "$TMP/Ritmo.zip" ~/Applications

open ~/Applications/Ritmo.app
echo "Listo: Ritmo quedó en ~/Applications y ya está abierto. La próxima vez búscalo con Spotlight."
