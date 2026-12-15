#!/usr/bin/env bash
# Build the game first. Use SDL 2.24+ for the test-only virtual devices.
set -euo pipefail
cd "$(dirname "$0")/../../.."
target=${1:-host}
case "$target" in
    host) compiler=("${CC:-cc}"); libs=("-L$(sdl2-config --prefix)/lib" -lSDL2) ;;
    unoq) compiler=("${ZIG:-build/zig}" cc -target aarch64-linux-gnu.2.34 -mcpu=cortex_a53)
          libs=("-L${SDL2_LIB_DIR:-build/sdk}" -lSDL2) ;;
    *) exit 64 ;;
esac
out="build/bellflower-pass/joy-$target"
mkdir -p "$out"
"${compiler[@]}" -O2 -std=c11 -Wall -Wextra -Werror -I"${SDL2_INCLUDE:-$(sdl2-config --prefix)/include/SDL2}" \
    games/bellflower-pass/tests/joycons.c "build/$target/bellflower-pass-obj/game.o" "${libs[@]}" -lm -o "$out/joycons"
if [[ "$target" == host ]]; then
    cd "$out"
    ./joycons
fi
