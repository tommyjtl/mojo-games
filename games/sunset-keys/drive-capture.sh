#!/usr/bin/env bash
# Rebuild P2 through P5 evidence from the recorded control streams. No source footage.
set -euo pipefail
cd "$(dirname "$0")/../.."
phase=${2:-p2}
[[ "$phase" = p2 || "$phase" = p3 || "$phase" = p4 || "$phase" = p5 ]] || exit 64
out=${1:-build/sunset-$phase}
mkdir -p "$out"
work=$(mktemp -d "$out/tmp.XXXXXX")
cleanup() {
    local file
    for file in "$work"/{f.raw,a.raw,movie.bgra,movie.pcm}; do
        if [[ -f "$file" ]]; then rm "$file"; fi
    done
    rmdir "$work"
}
trap cleanup EXIT
bin=${BIN:-build/host/sunset-keys}
evidence=games/sunset-keys/evidence/$phase

frame() {
    "$bin" --frames "$evidence/$1.keys" "$2" "$2" "$work/f.raw" >/dev/null
    ffmpeg -v error -y -f rawvideo -pix_fmt bgra -s 640x480 -i "$work/f.raw" \
        -frames:v 1 -pix_fmt rgb24 "$out/$1-$2.png"
}
sheet() {
    "$bin" --frames "$evidence/$1.keys" "$2" "$3" "$work/f.raw" >/dev/null
    ffmpeg -v error -y -f rawvideo -pix_fmt bgra -s 640x480 -i "$work/f.raw" \
        -vf "$4" -frames:v 1 "$out/$1-$2-$3.png"
}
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
encode_movie() {
    ffmpeg -v error -y -f rawvideo -pix_fmt bgra -r 30 -s 640x480 -i "$work/movie.bgra" \
        -f s16le -ar 48000 -ac 1 -i "$work/movie.pcm" -c:v libx264 -crf 16 -pix_fmt yuv420p \
        -c:a aac -b:a 96k -movflags +faststart "$out/$1.mp4"
    ffprobe -v error -show_entries stream=codec_name,width,height,r_frame_rate,sample_rate,nb_frames,duration -of compact "$out/$1.mp4"
}

if [[ "$phase" = p5 ]]; then
    for tick in 0 746 1720 2758 3900 5438 8820 9038 9039 12820 13153; do
        frame crossing "$tick"
    done
    # Selected gameplay at native speed, including the entire crossing.
    segment crossing 0 96
    segment crossing 612 126
    segment crossing 1320 255
    segment crossing 2532 117
    segment crossing 3460 96
    segment crossing 5112 129
    segment crossing 8540 168
    segment crossing 12604 135
    encode_movie sunset-keys

    # Matched fixes using the reviewer's controls and the release build.
    : > "$work/movie.bgra"
    : > "$work/movie.pcm"
    segment window-turn 170 200
    segment ../p4/deliver 5340 76
    segment probe 1044 118
    encode_movie retest
    exit
fi

if [[ "$phase" = p4 ]]; then
    for tick in 0 97 728 981 1668 4431 4950 5020 6343 6344 6519 7410; do
        frame deliver "$tick"
    done
    for tick in 2030 8220 10210 10670 11055 11056; do frame foot "$tick"; done
    for tick in 1944 2208 2404 2540; do frame look "$tick"; done
    frame retry 130
    frame retry 182
    frame pass 5224
    frame roam 244
    sheet deliver 6328 6372 'scale=280:-2,tile=4x3'
    sheet look 2148 2236 'crop=180:244:230:190,select=not(mod(n\,2)),tile=6x2'
    segment look 2080 126
    segment deliver 0 72
    segment deliver 648 135
    segment deliver 1436 101
    segment deliver 4740 109
    segment foot 1800 99
    segment foot 10036 162
    segment deliver 6140 133
    segment deliver 6892 135
    encode_movie sunset-keys
    "$bin" --frames "$evidence/deliver.keys" 0 7540 "$work/movie.bgra" >/dev/null
    "$bin" --pcm "$evidence/deliver.keys" 0 7543 "$work/movie.pcm"
    encode_movie last-reel
    exit
fi

if [[ "$phase" = p2 ]]; then
    frame lap 0
    frame lap 300
    frame lap 420
    frame lap 443
    frame lap 507
    frame lap 999
    frame lap 1360
    frame lap 4240
    frame lap 4580
    frame lap 4780
    sheet lap 426 458 'crop=284:236:170:144,tile=3x3'
    sheet wheels 708 728 'crop=324:174:155:190,tile=3x2'
    sheet wheels 827 847 'crop=324:174:155:190,tile=3x2'
    segment lap 0 174
    segment lap 1180 90
    segment lap 3420 144
    segment lap 3996 270
    segment wheels 652 63
    encode_movie drive
    exit
fi

for tick in 0 448 1268 1720 2020 2270 2758 3524 3900 5438 6130 7040 8900 12480 12953; do
    frame market "$tick"
done
for tick in 760 997 1536 4544 4818; do frame quay "$tick"; done
sheet market 1672 2152 'select=not(mod(n\,10)),scale=296:-2,tile=4x4'
sheet quay 604 1104 'select=not(mod(n\,8)),scale=280:-2,tile=4x4'
segment market 0 150
segment market 1140 285
segment market 2504 135
segment market 3460 90
segment market 5060 138
segment market 6056 85
segment market 8572 96
segment market 12440 123
segment quay 612 165
segment quay 1450 90
segment quay 4340 114
encode_movie harbor
# Continuous unedited district drive. Keep the peak raw frame file below 3 GB.
"$bin" --frames "$evidence/tour.keys" 0 9660 "$work/movie.bgra" >/dev/null
"$bin" --pcm "$evidence/tour.keys" 0 9663 "$work/movie.pcm"
encode_movie tour
