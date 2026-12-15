#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

target=${1:-host}
out="build/$target"
game=${2:-apex-coast}
case "$game" in
    apex-coast) ;;
    floodline|spillway) out="$out/$game-obj" ;;
    harbor-light) out="$out/harbor-light-obj" ;;
    *) echo "Unknown game: $game" >&2; exit 64 ;;
esac
source_dir="games/$game/src"
compiler=("${MOJO:-mojo}" build --emit object --fp-mode contract=off)
if [[ "$game" == harbor-light ]]; then
    compiler+=(-I games/apex-coast/src)
elif [[ "$game" == spillway ]]; then
    compiler+=(-I games/floodline/src)
fi
cc=("${CC:-cc}")
sdl_dir=${SDL2_INCLUDE:-"$(sdl2-config --prefix)/include/SDL2"}
libs=()

case "$target" in
    host)
        libs+=("-L$(sdl2-config --prefix)/lib" -lSDL2)
        ;;
    unoq)
        sdk=${SDL2_LIB_DIR:-build/sdk}
        if [[ ! -r "$sdk/libSDL2.so" ]]; then
            echo "Set SDL2_LIB_DIR to a directory with the UNO Q libSDL2.so. See README.md." >&2
            exit 1
        fi
        compiler+=(--target-triple aarch64-unknown-linux-gnu --target-cpu cortex-a53)
        cc=("${ZIG:-zig}" cc -target aarch64-linux-gnu.2.34 -mcpu=cortex_a53)
        libs+=("-L$sdk" -lSDL2)
        ;;
    *)
        echo "Usage: bash build.sh [host|unoq] [apex-coast|floodline|harbor-light|spillway]" >&2
        exit 64
        ;;
esac
mkdir -p "$out"
"${compiler[@]}" "$source_dir/game.mojo" -o "$out/game.o"
"${cc[@]}" -O2 -std=c11 -Wall -Wextra -Werror -I"$sdl_dir" "$source_dir/sdl.c" \
    "$out/game.o" "${libs[@]}" -lm -o "build/$target/$game"
