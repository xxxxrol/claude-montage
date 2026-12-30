#!/usr/bin/env bash
# Asks several YouTube front-ends for a downloadable stream of <video-id> and
# reports which route survives from a GitHub runner.
set -uo pipefail

VID="${1:-pJ0auP7dbcY}"

echo "=== 1. yt-dlp plain"
timeout 60 yt-dlp -J --no-warnings "https://www.youtube.com/watch?v=$VID" > /tmp/plain.json 2>/tmp/plain.err \
  && echo "PLAIN OK" || { echo "PLAIN FAIL"; tail -n 3 /tmp/plain.err; }

echo "=== 2. yt-dlp + bgutil script provider"
if [ ! -f /tmp/bgutil/server/build/generate_once.js ]; then
  rm -rf /tmp/bgutil
  git clone --depth 1 -q https://github.com/Brainicism/bgutil-ytdlp-pot-provider /tmp/bgutil 2>/dev/null
  (cd /tmp/bgutil/server && npm i -s >/dev/null 2>&1 && npx tsc >/dev/null 2>&1) && echo "bgutil built" || echo "bgutil build failed"
fi
ls /tmp/bgutil/server/build/generate_once.js 2>/dev/null

timeout 180 yt-dlp -J --no-warnings \
  --extractor-args "youtubepot-bgutilscript:script_path=/tmp/bgutil/server/build/generate_once.js" \
  "https://www.youtube.com/watch?v=$VID" > /tmp/pot.json 2>/tmp/pot.err \
  && echo "POT OK" || { echo "POT FAIL"; tail -n 3 /tmp/pot.err; }

echo "=== 3. invidious"
for inst in https://inv.nadeko.net https://invidious.nerdvpn.de https://yewtu.be https://iv.melmac.space https://invidious.privacyredirect.com; do
  echo "-- $inst"
  timeout 25 curl -sS -m 20 "$inst/api/v1/videos/$VID?fields=title,formatStreams" -o /tmp/iv.json 2>/dev/null \
    && head -c 260 /tmp/iv.json && echo || echo "  (no answer)"
done

echo "=== 4. piped"
for p in https://pipedapi.kavin.rocks https://api.piped.yt https://pipedapi.reallyaweso.me; do
  echo "-- $p"
  timeout 25 curl -sS -m 20 "$p/streams/$VID" -o /tmp/pp.json 2>/dev/null \
    && head -c 260 /tmp/pp.json && echo || echo "  (no answer)"
done

echo "=== done"
