#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
compiler=${MOJO:-build/venv/bin/mojo}
[[ -x "$compiler" ]] || compiler=${MOJO:-mojo}
mkdir -p build/host
"$compiler" build --fp-mode contract=off games/sunset-keys/src/game.mojo \
    -Xlinker "-L$(sdl2-config --prefix)/lib" -Xlinker -lSDL2 -o build/host/sunset-keys
app="build/host/Sunset Keys.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
cp games/sunset-keys/Info.plist "$app/"
cp games/sunset-keys/LICENSE games/sunset-keys/NOTICE "$app/Resources/"
cp LICENSE "$app/Resources/LICENSE-MIT"
cp build/host/sunset-keys "$app/MacOS/"
