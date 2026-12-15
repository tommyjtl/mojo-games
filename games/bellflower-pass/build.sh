#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
target=${1:-host}
out=build/$target
obj=$out/bellflower-pass-obj
src=games/bellflower-pass/src
mojo=${MOJO:-build/venv/bin/mojo}
[[ -x "$mojo" ]] || mojo=${MOJO:-mojo}
compiler=("$mojo" build --emit object --fp-mode contract=off)
cc=("${CC:-cc}")
case "$target" in
    host) lib=$(sdl2-config --prefix)/lib ;;
    unoq)
        compiler+=(--target-triple aarch64-unknown-linux-gnu --target-cpu cortex-a53)
        cc=("${ZIG:-build/zig}" cc -target aarch64-linux-gnu.2.34 -mcpu=cortex_a53)
        lib=${SDL2_LIB_DIR:-build/sdk}
        test -r "$lib/libSDL2.so" || { echo 'SDL2_LIB_DIR needs the ARM64 libSDL2.so'; exit 1; }
        ;;
    *) echo "Usage: bash games/bellflower-pass/build.sh [host|unoq]" >&2; exit 64 ;;
esac
mkdir -p "$obj"
"${compiler[@]}" "$src/game.mojo" -o "$obj/game.o"
"${cc[@]}" -O2 -std=c11 -Wall -Wextra -Werror -I"${SDL2_INCLUDE:-$(sdl2-config --prefix)/include/SDL2}" \
    "$src/sdl.c" "$obj/game.o" -L"$lib" -lSDL2 -lm -o "$out/bellflower-pass"
