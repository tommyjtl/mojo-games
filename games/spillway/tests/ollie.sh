#!/usr/bin/env bash
# From the repository root, first build the host game.
set -euo pipefail
cd "$(dirname "$0")/../../.."
out=${OUT:-build/spillway/ollie}
mkdir -p "$out"
cc -std=c11 -O2 -Wall -Wextra -Werror $(sdl2-config --cflags) games/spillway/tests/ollie.c \
    "${OBJ:-build/host/spillway-obj/game.o}" $(sdl2-config --libs) -lm -o "$out/test-ollie"
cd "$out"
./test-ollie
ffmpeg -v error -y -f rawvideo -pixel_format bgr0 -video_size 640x480 -framerate 60 -i ollie.bgr0 \
  -f s16le -ar 48000 -ac 1 -i ollie.s16 -c:v libx264 -pix_fmt yuv420p -crf 19 \
  -c:a aac -b:a 128k -movflags +faststart ollie.mp4
