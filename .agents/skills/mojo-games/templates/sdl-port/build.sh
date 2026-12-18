#!/usr/bin/env bash
# Run from the checkout root. The optional argument is the output binary.
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
out=${1:-build/sdl-port}
mkdir -p "$(dirname "$out")"

link=(-Xlinker -lSDL2)
case "$(uname -s)" in
    Linux) link+=(-Xlinker -lGL) ;;
    Darwin) link=(-Xlinker "-L$(sdl2-config --prefix)/lib" "${link[@]}"
                  -Xlinker -framework -Xlinker OpenGL) ;;
    *) echo 'Expected Linux or macOS' >&2; exit 1 ;;
esac
"${MOJO:-mojo}" build "$src/main.mojo" "${link[@]}" -o "$out"
