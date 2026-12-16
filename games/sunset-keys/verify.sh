#!/usr/bin/env bash
# Mac release check against the saved, read-only inputs and RGB references.
# Run after building. BIN can point at the executable from a clean checkout.
set -euo pipefail
cd "$(dirname "$0")/../.."
bin=${BIN:-build/host/sunset-keys}
ev=games/sunset-keys/evidence
out=$(mktemp -d "${TMPDIR:-/tmp}/sunset-verify.XXXXXX")
echo "Scratch directory $out" >&2
compiler=${MOJO:-build/venv/bin/mojo}
[[ -x "$compiler" ]] || compiler=${MOJO:-mojo}
"$compiler" build --fp-mode contract=off -I games/sunset-keys/src games/sunset-keys/tests/release.mojo \
    -Xlinker "-L$(sdl2-config --prefix)/lib" -Xlinker -lSDL2 -o "$out/release"
"$out/release" "$ev/p5/crossing.keys"
run_game() {
    env -i PATH=/usr/bin:/bin "$bin" "$@"
}
run_game --check "$out/route.keys" "$out/corner.keys" >"$out/p1"
run_game --check-drive "$ev/p2/lap.keys" >"$out/p2"
run_game --check-city "$ev/p3" >"$out/p3"
run_game --check-reel "$ev/p4" >"$out/p4"
cmp "$ev/route.keys" "$out/route.keys"
cmp "$ev/corner.keys" "$out/corner.keys"
cmp "$ev/check.log" "$out/p1"
for phase in p2 p3 p4; do
    cmp "$ev/$phase/check.log" "$out/$phase"
done
echo "PASS phase checks 1 through 4 and both regenerated P1 inputs"
# Include early inputs as repeatability probes. Only accepted runs and
# explicitly recorded retests are compared with archived telemetry.
for tape in "$ev"/*.keys "$ev"/p[234]/*.keys "$ev"/p5/*.keys "$ev"/p5/fixed/*.keys; do
    key=${tape%.keys}
    run_game --replay "$tape" > "$out/a"
    run_game --replay "$tape" > "$out/b"
    cmp "$out/a" "$out/b"
    expected="$key-replay.log"
    case "$key" in
        */p2/lap|*/p4/deliver|*/p4/foot|*/p4/roam|*/p4/retry|*/p4/look|*/p4/pass|*/p5/crossing)
            expected="$key.log" ;;
        */p5/fixed/*) expected="$key.log" ;;
        */p5/*smoke) expected="$key-replay.log" ;;
        */p5/*) expected="$ev/p5/after/${key##*/}.log" ;;
        */p3/market1|*/p3/drive60) expected="$key-retest.log" ;;
        */p2/initial|*/p2/window|*/p2/wheels|*/p4/first-booth)
            echo "PASS twice ${key#"$ev/"}"
            continue ;;
    esac
    case "$key" in
        */p4/retry|*/p4/roam|*/p4/window)
            # The ferry trim shortens the boom. Pin the entire corrected
            # trace, and independently compare every other P4 field.
            cmp "$out/a" "$ev/p5/after/${key##*/}.log"
            sed -E 's/ arm [^ ]+/ arm/' "$expected" > "$out/prior"
            sed -E 's/ arm [^ ]+/ arm/' "$out/a" > "$out/current"
            cmp "$out/prior" "$out/current" ;;
        *) cmp "$out/a" "$expected" ;;
    esac
    echo "PASS twice + log ${key#"$ev/"}"
done
# Compare decoded pixels rather than depending on a particular PNG encoder.
frames=0
for png in "$ev"/*.png "$ev"/p[234]/*.png "$ev"/p5/after/*.png; do
    key=${png%.png}
    tape="${key%-*}.keys"
    tick=${key##*-}
    case "$png" in
        */p5/after/deliver-*) tape="$ev/p4/deliver.keys" ;;
        */p5/after/pass-*|*/p5/after/roam-*) tape="$ev/p4/${tape##*/}" ;;
        */p5/after/*) tape="$ev/p5/${tape##*/}" ;;
    esac
    if [[ ! -f "$tape" || ! "$tick" =~ ^[0-9]+$ || "$png" == */initial-300.png ]]; then
        continue
    fi
    run_game --frames "$tape" "$tick" "$tick" "$out/current.bgra" >/dev/null
    ffmpeg -v error -y -s 640x480 -f rawvideo -pix_fmt bgra -i "$out/current.bgra" \
        -frames:v 1 -pix_fmt rgb24 -f rawvideo "$out/current.rgb"
    ffmpeg -v error -y -i "$png" -frames:v 1 -pix_fmt rgb24 -f rawvideo "$out/saved.rgb"
    # Preserve the original references. These two views must change
    # under the projecting structures, then match their P5 images below.
    case "$png" in
        */p4/roam-244.png|*/p4/pass-5224.png)
            if cmp -s "$out/current.rgb" "$out/saved.rgb"; then
                echo "Missing camera correction $png" >&2; exit 1
            fi
            echo "CHANGED camera ${key#"$ev/"}"
            continue ;;
    esac
    cmp "$out/current.rgb" "$out/saved.rgb" || { echo "MISMATCH $png" >&2; exit 1; }
    echo "PASS RGB ${key#"$ev/"}"
    frames=$((frames + 1))
done
[[ $frames -ge 86 ]] || { echo "Missing frame references" >&2; exit 1; }
echo "Matched $frames native 640x480 RGB frames."
