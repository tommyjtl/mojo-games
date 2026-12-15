#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
mkdir -p build/bell-tests
for name in joycons events menu; do
    cc -std=c11 -O2 -Wall -Wextra -Werror $(sdl2-config --cflags) "games/bellflower-pass/tests/$name.c" \
        build/host/bellflower-pass-obj/game.o $(sdl2-config --libs) -lm -o "build/bell-tests/$name"
    (cd build/bell-tests && "./$name")
done
cc -O2 -Wall -Wextra -Werror -framework Cocoa $(sdl2-config --cflags) games/bellflower-pass/tests/keyboard.m \
    build/host/bellflower-pass-obj/game.o $(sdl2-config --libs) -lm -o build/bell-tests/keys
build/bell-tests/keys
