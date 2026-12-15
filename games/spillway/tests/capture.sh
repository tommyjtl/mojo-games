#!/usr/bin/env bash
# Lossless stills plus two silent 30 fps extracts of the fixed-step replay.
set -euo pipefail
cd "$(dirname "$0")/../../.."
suite=games/spillway
ev=$suite/evidence
out=build/spillway/mac
mkdir -p "$out" "$ev"
while read -r frame line step; do
    build/host/spillway --line "$line" --snapshot "$step" "$out/$frame.bmp"
    magick "$out/$frame.bmp" -strip "$ev/$frame.png"
done < "$suite/tests/frames.tsv"
(cd "$out" && shasum -a 256 *.bmp) > "$ev/mac-frames.sha256"
for line in clean early; do
    for ((step=2072; step<2960; step+=4)); do
        build/host/spillway --line "$line" --snapshot "$step" build/spillway/motion.bmp
        cat build/spillway/motion.bmp
    done | ffmpeg -y -v error -framerate 30 -f image2pipe -vcodec bmp -i - \
        -c:v libx264 -crf 17 -pix_fmt yuv420p -movflags +faststart "$ev/$line.mp4"
done
