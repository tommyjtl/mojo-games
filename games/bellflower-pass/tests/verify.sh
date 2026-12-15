#!/usr/bin/env bash
# Run from this checkout on Apple silicon. The board is never contacted.
set -euo pipefail
cd "$(dirname "$0")/../../.."
dir=games/bellflower-pass
out=$dir/evidence
bin=build/host/bellflower-pass
{
    uname -sm
    sw_vers
    "${MOJO:-build/venv/bin/mojo}" --version
    sdl2-config --version
    bash "$dir/build.sh" host
    file "$bin"
    otool -L "$bin"
    nm -u build/host/bellflower-pass-obj/game.o
    shasum -a 256 "$bin" "$dir"/src/*
} >"$out/host.log" 2>&1
env -i PATH=/usr/bin:/bin "$bin" --check >"$out/check.log"
bash "$dir/tests/inputs.sh" >"$out/inputs.log" 2>&1
bash "$dir/tests/pad.sh" >"$out/pad.log" 2>&1
cp build/bell-tests/{safe,cut,miss}.pad "$out/"
"$bin" --demo --replay "$out/safe.pad" >"$out/paced.log" 2>&1
{
    "${ZIG:-build/zig}" version
    bash "$dir/build.sh" unoq
    file build/unoq/bellflower-pass
    shasum -a 256 build/unoq/bellflower-pass
} >"$out/arm64.log" 2>&1
