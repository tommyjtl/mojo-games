#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
base=games/bellflower-pass
mkdir -p build/bell-tests
cc -std=c11 -O2 -Wall -Wextra -Werror $(sdl2-config --cflags) "$base/tests/pad.c" \
    build/host/bellflower-pass-obj/game.o $(sdl2-config --libs) -lm -o build/bell-tests/pad
bin=build/host/bellflower-pass
for trial in safe-10142 cut-9662 miss-11021; do
    line=${trial%-*}
    ticks=${trial#*-}
    target=build/bell-tests/$line
    echo "$trial"
    "$bin" --line "$line" --record "$target.plan" --snapshot "$ticks" "$target.bmp" >"$target.expected"
    build/bell-tests/pad "$target.plan" "$target.pad"
    test "$(wc -c < "$target.pad")" -eq "$((ticks*24))"
    "$bin" --replay "$target.pad" --snapshot "$ticks" "$target-replay.bmp" >"$target.actual"
    cat "$target.actual"
    cmp "$target.expected" "$target.actual"
    cmp "$target.bmp" "$target-replay.bmp"
    echo "PASS identical finish telemetry and pixels"
done
head -c 60480 build/bell-tests/safe.pad > build/bell-tests/prefix
head -c 60480 build/bell-tests/cut.pad | cmp build/bell-tests/prefix -
head -c 60480 build/bell-tests/miss.pad | cmp build/bell-tests/prefix -
echo "PASS first 2520 ticks byte-identical"
