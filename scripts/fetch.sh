#!/usr/bin/env bash
# Downloads a slice of the source film.
#   fetch.sh <youtube-url> <output-file> [start-end] [max-height]
#
# YouTube frequently answers GitHub runners with "sign in to confirm you're not
# a bot", so once every player client has failed the script remembers that
# (work/youtube_blocked) and falls back to the film's own mirror on
# download.blender.org — same film, CC-BY, no challenge.
set -euo pipefail

URL="$1"
OUT="$2"
SECTION="${3:-}"
HEIGHT="${4:-360}"

MIRROR_SD="https://download.blender.org/demo/movies/ToS/tears_of_steel_720p.mov"
MIRROR_HD="https://download.blender.org/demo/movies/ToS/ToS-4k-1920.mov.zip"
BLOCKED="work/youtube_blocked"

mkdir -p "$(dirname "$OUT")" work
rm -f "$OUT"

FORMAT="bv*[height<=${HEIGHT}]+ba/b[height<=${HEIGHT}]/b"

attempt() {
  local label="$1"; shift
  echo "== yt-dlp attempt: ${label}"
  local args=(--no-playlist --no-warnings --retries 2 --merge-output-format mp4 -f "$FORMAT")
  if [ -n "$SECTION" ]; then
    args+=(--download-sections "*${SECTION}" --force-keyframes-at-cuts)
  fi
  if yt-dlp "${args[@]}" "$@" -o "$OUT" "$URL"; then
    echo "== ok: ${label}"
    return 0
  fi
  echo "== failed: ${label}"
  return 1
}

if [ ! -f "$BLOCKED" ]; then
  if attempt "impersonate chrome" --impersonate chrome; then exit 0; fi
  if attempt "android_vr" --extractor-args "youtube:player_client=android_vr"; then exit 0; fi
  if attempt "ios + impersonate" --extractor-args "youtube:player_client=ios" --impersonate chrome; then exit 0; fi
  if attempt "mweb + impersonate" --extractor-args "youtube:player_client=mweb" --impersonate chrome; then exit 0; fi
  if attempt "tv" --extractor-args "youtube:player_client=tv"; then exit 0; fi
  if attempt "plain"; then exit 0; fi
  touch "$BLOCKED"
  echo "== youtube blocked for this runner, using the Blender mirror next time"
fi

if [ "$HEIGHT" -ge 1080 ]; then
  SRC="work/source-hd.mov"
  if [ ! -s "$SRC" ]; then
    mkdir -p work/hd
    curl -L --fail --retry 3 -o work/source-hd.zip "$MIRROR_HD"
    unzip -o -q work/source-hd.zip -d work/hd
    mv "$(ls work/hd/*.mov | head -n 1)" "$SRC"
    rm -rf work/hd work/source-hd.zip
  fi
else
  SRC="work/source.mov"
  if [ ! -s "$SRC" ]; then
    curl -L --fail --retry 3 -o "$SRC" "$MIRROR_SD"
  fi
fi

echo "== source: $SRC"

to_seconds() {
  awk -F: '{ if (NF == 2) print $1 * 60 + $2; else print $1 }' <<< "$1"
}

if [ -n "$SECTION" ]; then
  START="$(to_seconds "${SECTION%-*}")"
  END="$(to_seconds "${SECTION#*-}")"
  DUR="$(awk "BEGIN{print ${END} - ${START}}")"
  ffmpeg -y -v error -ss "$START" -t "$DUR" -i "$SRC" \
    -vf "scale=-2:${HEIGHT}" -c:v libx264 -preset veryfast -crf 18 \
    -c:a aac -movflags +faststart "$OUT"
else
  ffmpeg -y -v error -i "$SRC" -vf "scale=-2:${HEIGHT}" \
    -c:v libx264 -preset veryfast -crf 20 -c:a aac -movflags +faststart "$OUT"
fi

ls -la "$OUT"
