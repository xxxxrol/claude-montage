#!/usr/bin/env bash
# Slices the quote windows in edit/quotes.tsv out of the episode audio.
# quotes.tsv: <name><TAB><start-sec><TAB><end-sec>
set -euo pipefail

URL="https://api.hosting.thmanyah.com/episodeAudioFile/3509/file.mp3"
mkdir -p assets

while read -r name start end || [ -n "${name:-}" ]; do
  [ -z "${name:-}" ] && continue
  case "$name" in \#*) continue ;; esac
  dur="$(awk -v a="$start" -v b="$end" 'BEGIN{printf "%.2f", b - a}')"
  echo "== quote ${name}: ${start}s +${dur}s"
  ffmpeg -y -v error -nostdin -ss "$start" -t "$dur" -i "$URL" \
    -vn -ac 2 -ar 44100 -c:a aac -b:a 160k "assets/${name}.m4a" < /dev/null
  ls -la "assets/${name}.m4a"
done < edit/quotes.tsv

echo "--- assets ---"
ls -la assets
