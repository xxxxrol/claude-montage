#!/usr/bin/env bash
# Second route survey: cobalt instances + a wider invidious sweep.
set -uo pipefail

VID="${1:-pJ0auP7dbcY}"
URL="https://www.youtube.com/watch?v=$VID"

echo "=== cobalt"
for api in https://cobalt-api.kwiatekmiki.com/ https://cobalt-backend.canine.tools/ https://cobalt-api.ayo.tf/ https://api.cobalt.tools/ https://co.eepyy.moe/ https://cobalt.255x.ru/; do
  echo "-- $api"
  timeout 40 curl -sS -m 35 -X POST "$api" \
    -H "Accept: application/json" -H "Content-Type: application/json" \
    -d "{\"url\":\"$URL\",\"videoQuality\":\"720\",\"filenameStyle\":\"basic\"}" \
    | head -c 400
  echo
done

echo "=== invidious (api/v1/videos, formatStreams only)"
for inst in https://invidious.jing.rocks https://inv.zzls.xyz https://invidious.f5.si https://invidious.privacydev.net https://iv.datura.network https://invidious.reallyaweso.me https://invidious.adminforge.de https://inv.tux.pizza https://invidious.materialio.us; do
  printf '%s -> ' "$inst"
  timeout 25 curl -sS -m 20 "$inst/api/v1/videos/$VID?fields=formatStreams" -o /tmp/iv.json 2>/dev/null \
    && head -c 160 /tmp/iv.json | tr -d '\n' || printf '(no answer)'
  echo
done

echo "=== done"
