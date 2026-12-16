"""Regenerate local, silent study excerpts from three local source videos.

Usage: python3 prepare.py /path/to/source-directory
Each input filename must contain its YouTube ID. No download or game build.
"""
import argparse
import json
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
MEDIA = HERE / "media"
STUDY = json.loads((HERE / "shots.js").read_text().split("window.study = ", 1)[1].strip().removesuffix(";"))


def ffmpeg(*args):
    subprocess.run(["ffmpeg", "-v", "error", "-nostdin", "-y", *map(str, args)], check=True)


def prepare(directory):
    files = {}
    for key, source in STUDY["sources"].items():
        matches = [p for p in directory.iterdir() if source["id"] in p.name
                   and p.suffix.lower() in {".mp4", ".mkv", ".webm", ".mov"}]
        if len(matches) != 1:
            raise SystemExit(f'Expected one video containing {source["id"]} in {directory}')
        files[key] = matches[0].resolve()
    MEDIA.mkdir(exist_ok=True)
    # Validate all new outputs before replacing any existing study material.
    with tempfile.TemporaryDirectory(dir=MEDIA) as temp:
        work = Path(temp)
        concat, chapters, seconds = [], [";FFMETADATA1"], 0
        for number, shot in enumerate(STUDY["shots"], 1):
            name = shot["id"]
            start, end = shot["in"], shot["out"]
            assert start <= min(shot["stills"]) <= max(shot["stills"]) < end
            length = end - start
            clip = work / f"{name}.mp4"
            ffmpeg("-ss", start, "-i", files[shot["source"]], "-t", length, "-an",
                   "-map_metadata", "-1", "-vf", "fps=fps=30:start_time=0,scale=854:480,colorspace=all=bt709,setsar=1",
                   "-c:v", "libx264", "-crf", 19, "-preset", "fast", "-g", 30,
                   "-pix_fmt", "yuv420p", "-movflags", "+faststart", clip)
            print(name, length, subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "stream=nb_frames,duration", "-of","csv=p=0",clip]).decode().strip())
            for mark in shot["stills"]:
                ffmpeg("-ss", mark - start, "-i", clip, "-frames:v", 1, "-q:v", 2,
                       work / f"{name}-{mark}.jpg")
            concat.append(f"file '{clip.name}'")
            chapters.extend(["[CHAPTER]", "TIMEBASE=1/1000", f"START={seconds*1000}",
                             f"END={(seconds+length)*1000}", f"title={number:02} {shot['title']}"])
            seconds += length
        (work / "cut.txt").write_text("\n".join(concat) + "\n")
        (work / "chapters.txt").write_text("\n".join(chapters) + "\n")
        reel = work / "sunset-keys-study.mp4"
        ffmpeg("-f", "concat", "-safe", 1, "-i", work / "cut.txt",
               "-f", "ffmetadata", "-i", work / "chapters.txt", "-map", "0:v",
               "-map_chapters", 1, "-map_metadata", 1, "-c", "copy", "-movflags", "+faststart", reel)
        report = json.loads(subprocess.check_output([
            "ffprobe", "-v", "error", "-show_chapters", "-show_streams", "-of", "json", reel]))
        video = next(x for x in report["streams"] if x["codec_type"] == "video")
        if int(video["nb_frames"]) != seconds * 30 or len(report["chapters"]) != len(concat):
            raise SystemExit(f"Expected {seconds * 30} frames and {len(concat)} chapters, found {video['nb_frames']} and {len(report['chapters'])}")
        if len(list(work.glob("*.jpg"))) != sum(len(s["stills"]) for s in STUDY["shots"]):
            raise SystemExit("Missing reference still")
        for path in work.iterdir():
            if path.suffix in {".jpg", ".mp4"}:
                path.replace(MEDIA / path.name)
        print(f"{seconds} seconds · {len(concat)} chapters · {video['nb_frames']} frames")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    prepare(parser.parse_args().directory)
