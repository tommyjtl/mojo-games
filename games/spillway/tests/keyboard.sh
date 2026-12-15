#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
mkdir -p build/spillway/keyboard
cc -O2 -Wall -Wextra -Werror -framework Cocoa $(sdl2-config --cflags) games/spillway/tests/keyboard.m \
    build/host/spillway-obj/game.o $(sdl2-config --libs) -lm -o build/spillway/keyboard/test-keys
cd build/spillway/keyboard
./test-keys
