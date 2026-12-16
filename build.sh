#!/bin/zsh
# Compila Ritmo y corre las pruebas.
#   ./build.sh            compila para este Mac y lo instala en ~/Applications
#   ./build.sh --release  compila universal (Apple Silicon + Intel) y deja build/Ritmo.zip
set -euo pipefail
cd "$(dirname "$0")"

MIN_OS=15.0
APP=build/Ritmo.app
MODE=${1:-}
ARCHS=($(uname -m))
[[ "$MODE" == "--release" ]] && ARCHS=(arm64 x86_64)

rm -rf build
mkdir -p build "$APP/Contents/MacOS" "$APP/Contents/Resources"

swiftc -swift-version 5 -target "$(uname -m)-apple-macos$MIN_OS" \
  Sources/Constants.swift Sources/Models.swift Sources/Utils/*.swift Tests/main.swift \
  -o build/tests
build/tests

for arch in $ARCHS; do
  swiftc -O -swift-version 5 -target "$arch-apple-macos$MIN_OS" -parse-as-library \
    Sources/**/*.swift \
    -o "build/Ritmo-$arch"
done
lipo -create build/Ritmo-* -output "$APP/Contents/MacOS/Ritmo"

cp Info.plist "$APP/Contents/"
cp Resources/AppIcon.icns Resources/Sounds/*.wav "$APP/Contents/Resources/"
# Requisito fijo por bundle id: así macOS no olvida el permiso de Calendario al recompilar.
codesign --force --sign - --requirements '=designated => identifier "local.ritmo.widget"' "$APP"

if [[ "$MODE" == "--release" ]]; then
  ditto -c -k --keepParent "$APP" build/Ritmo.zip
  echo "Listo: build/Ritmo.zip"
else
  rm -rf ~/Applications/Ritmo.app
  cp -R "$APP" ~/Applications/
  echo "Instalado en ~/Applications/Ritmo.app"
fi
