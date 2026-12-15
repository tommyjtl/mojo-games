#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
mkdir -p build/spillway
cc -std=c11 -O2 -Wall -Wextra -Werror $(sdl2-config --cflags) games/spillway/tests/pad_run.c \
    build/host/spillway-obj/game.o $(sdl2-config --libs) -lm -o build/spillway/pad_run
cd build/spillway
./pad_run
