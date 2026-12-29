#!/usr/bin/env bash
# Downloads a slice of the source film with yt-dlp.
#   fetch.sh <url> <output-file> [start-end] [max-height]
# Tries several YouTube player clients because GitHub runners sit on
# datacenter IPs that YouTube likes to challenge.
set -euo pipefail

URL="$1"
OUT="$2"
SECTION="${3:-}"
HEIGHT="${4:-360}"

mkdir -p "$(dirname "$OUT")"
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

attempt "impersonate chrome" --impersonate chrome && exit 0
attempt "android_vr" --extractor-args "youtube:player_client=android_vr" && exit 0
attempt "ios + impersonate" --extractor-args "youtube:player_client=ios" --impersonate chrome && exit 0
attempt "mweb + impersonate" --extractor-args "youtube:player_client=mweb" --impersonate chrome && exit 0
attempt "tv" --extractor-args "youtube:player_client=tv" && exit 0
attempt "plain" && exit 0

echo "all yt-dlp attempts failed"
exit 1
