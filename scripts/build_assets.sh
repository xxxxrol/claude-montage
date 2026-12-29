#!/usr/bin/env bash
# Downloads every slice listed in edit/clips.tsv into assets/<name>.mp4
# Line format: <name><TAB><start><TAB><end>   (times as mm:ss)
set -euo pipefail

URL="https://www.youtube.com/watch?v=R6MlUcmOul8"
mkdir -p assets

# soundtrack (CC-BY, Blender) — cut on its beat
if [ ! -s assets/music.mp3 ]; then
  curl -L --fail --retry 3 -o assets/music.mp3 \
    "https://download.blender.org/demo/movies/ToS/Tears-Of-Steel-OST/03%20The%20battle.mp3"
fi

while IFS=$'\t' read -r name start end || [ -n "${name:-}" ]; do
  [ -z "${name:-}" ] && continue
  case "$name" in \#*) continue ;; esac
  echo "== clip ${name}: ${start}-${end}"
  bash scripts/fetch.sh "$URL" "assets/${name}.mp4" "${start}-${end}" 1080
done < edit/clips.tsv

ls -la assets
