#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
mkdir -p build/spillway
cc -std=c11 -O2 -Wall -Wextra -Werror $(sdl2-config --cflags) games/spillway/tests/controller.c \
    build/host/spillway-obj/game.o $(sdl2-config --libs) -lm -o build/spillway/controller
cd build/spillway
./controller
