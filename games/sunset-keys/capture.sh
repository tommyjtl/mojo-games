#!/usr/bin/env bash
# Rebuild P1 evidence from the recorded control streams. No source footage.
set -euo pipefail
cd "$(dirname "$0")/../.."
out=${1:-build/sunset-captures}
mkdir -p "$out"
work=$(mktemp -d "$out/tmp.XXXXXX")
trap 'rm -rf "$work"' EXIT
bin=build/host/sunset-keys
evidence=games/sunset-keys/evidence

frame() {
    "$bin" --frames "$evidence/$1.keys" "$2" "$2" "$work/f.raw" >/dev/null
    ffmpeg -v error -y -f rawvideo -pix_fmt bgra -s 640x480 -i "$work/f.raw" \
        -frames:v 1 -pix_fmt rgb24 "$out/$1-$2.png"
}
for t in 0 481 943 1040 2110 3420 4880 7230; do frame route "$t"; done
for t in 640 972 1008 1124 1550; do frame corner "$t"; done
frame field 340
frame field 495
frame field 652
frame street 2348
frame street 2435

sheet() {
    "$bin" --frames "$evidence/$1.keys" "$2" "$3" "$work/f.raw" >/dev/null
    ffmpeg -v error -y -f rawvideo -pix_fmt bgra -s 640x480 -i "$work/f.raw" \
        -vf "$4" -frames:v 1 "$out/$1-$2-$3.png"
}
sheet corner 932 1008 'scale=220:-2,tile=5x4'
sheet side 266 370 'crop=190:230:224:156,select=not(mod(n\,2)),tile=7x2'
sheet side 604 668 'crop=230:274:198:136,tile=6x3'

# First argument is a tape, second a starting tick, third a frame count.
# Cut both BGRA and PCM on exact 4-tick boundaries at 30 frames per second.
segment() {
    local tape="$evidence/$1.keys"
    local end=$(( $2 + 4 * $3 ))
    "$bin" --frames "$tape" "$2" "$(( end - 4 ))" "$work/f.raw" >/dev/null
    "$bin" --pcm "$tape" "$2" "$(( end - 1 ))" "$work/a.raw"
    cat "$work/f.raw" >> "$work/movie.bgra"
    cat "$work/a.raw" >> "$work/movie.pcm"
}
segment route 72 132
segment route 812 126
segment route 1952 72
segment route 3220 120
segment route 4680 90
segment corner 328 204
segment side 264 96
segment street 2120 96
ffmpeg -v error -y -f rawvideo -pix_fmt bgra -r 30 -s 640x480 -i "$work/movie.bgra" \
    -f s16le -ar 48000 -ac 1 -i "$work/movie.pcm" -c:v libx264 -crf 16 -pix_fmt yuv420p \
    -c:a aac -b:a 96k -movflags +faststart "$out/walk.mp4"
ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,sample_rate,nb_frames,duration -of compact "$out/walk.mp4"
