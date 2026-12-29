#!/usr/bin/env bash
# Downloads every slice listed in edit/clips.tsv into assets/<name>.mp4
# and prepares the 26 s music bed (assets/bgm.mp3).
# clips.tsv line format: <name><TAB><start><TAB><end>   (times as mm:ss)
set -euo pipefail

URL="https://www.youtube.com/watch?v=R6MlUcmOul8"
mkdir -p assets

# soundtrack (CC-BY, Blender Foundation) — a 26 s bed with fades
if [ ! -s assets/music.mp3 ]; then
  curl -L --fail --retry 3 -o assets/music.mp3 \
    "https://download.blender.org/demo/movies/ToS/Tears-Of-Steel-OST/03%20The%20battle.mp3"
fi

if [ ! -s assets/bgm.m4a ]; then
  LEN="$(ffprobe -v error -show_entries format=duration -of csv=p=0 assets/music.mp3)"
  START="$(awk -v d="$LEN" 'BEGIN{ s = d * 0.40; if (s < 0) s = 0; printf "%d", s }')"
  echo "== music: ${LEN}s long, taking 26s from ${START}s"
  ffmpeg -y -v error -nostdin -ss "$START" -t 26 -i assets/music.mp3 \
    -af "afade=t=in:st=0:d=0.25,afade=t=out:st=24.2:d=1.8,loudnorm=I=-14:TP=-1.5:LRA=11" \
    -c:a aac -b:a 192k assets/bgm.m4a
fi

while read -r name start end || [ -n "${name:-}" ]; do
  [ -z "${name:-}" ] && continue
  case "$name" in \#*) continue ;; esac
  echo "== clip ${name}: ${start}-${end}"
  bash scripts/fetch.sh "$URL" "assets/${name}.mp4" "${start}-${end}" 1080 < /dev/null
done < edit/clips.tsv

ls -la assets
