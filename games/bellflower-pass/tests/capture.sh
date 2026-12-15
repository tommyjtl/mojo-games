#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../.."
dir=games/bellflower-pass
out=$dir/evidence
bin=build/host/bellflower-pass
tmp=build/bell-capture
mkdir -p "$tmp"
while read -r name tape tick; do
    printf '%s %s ' "$name" "$tape"
    if [[ "$tape" == auto || "$tape" == opening ]]; then
        "$bin" --line "$tape" --snapshot "$tick" "$tmp/$name.bmp"
    else
        "$bin" --replay "$out/$tape.pad" --snapshot "$tick" "$tmp/$name.bmp"
    fi
    sips -s format png "$tmp/$name.bmp" --out "$out/$name.png" >/dev/null
done < "$dir/tests/frames.tsv" >"$out/frames.log"
capture_segment() {
    local tape=$1 start=$2 ticks=$3
    "$bin" --replay "$out/$tape.pad" --movie "$start" "$ticks" "$tmp/$start"
}
{
    "$bin" --line auto --movie 0 480 "$tmp/0"
    capture_segment safe 480 240
    capture_segment safe 3320 240
    capture_segment miss 3072 300
    capture_segment cut 2700 624
    capture_segment cut 4740 288
    capture_segment cut 8220 684
    capture_segment cut 9422 240
    cat "$tmp"/{0,480,3320,3072,2700,4740,8220,9422}.bgra | \
        ffmpeg -loglevel error -y -f rawvideo -pix_fmt bgra -s 640x480 -r 30 -i pipe:0 \
        -f s16le -ar 48000 -ac 1 -i "concat:$tmp/0.pcm|$tmp/480.pcm|$tmp/3320.pcm|$tmp/3072.pcm|$tmp/2700.pcm|$tmp/4740.pcm|$tmp/8220.pcm|$tmp/9422.pcm" \
        -vf 'tpad=stop_mode=clone:stop_duration=1.5' -af 'apad=pad_dur=1.5' \
        -c:v libx264 -pix_fmt yuv420p -crf 16 -c:a aac -b:a 144k -movflags +faststart "$out/descent.mp4"
    ffprobe -v error -show_entries stream=codec_name,width,height,duration,r_frame_rate,channels,sample_rate "$out/descent.mp4"
    ffmpeg -hide_banner -i "$out/descent.mp4" -vn -af volumedetect -f null - 2>&1 | grep 'volume:'
} >"$out/clip.log"
