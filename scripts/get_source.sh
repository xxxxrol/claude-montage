#!/usr/bin/env bash
# Makes sure a local copy of the source film exists and prints its path.
#   get_source.sh <max-height>   ->  work/source.mov (sd) or work/source-hd.mov (hd)
set -euo pipefail

HEIGHT="${1:-360}"
MIRROR_SD="https://download.blender.org/demo/movies/ToS/tears_of_steel_720p.mov"
MIRROR_HD="https://download.blender.org/demo/movies/ToS/ToS-4k-1920.mov.zip"

mkdir -p work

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

echo "$SRC"
