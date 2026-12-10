#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for size in 86 108 128 172; do
    dir="icons/${size}x${size}"
    mkdir -p "$dir"
    rsvg-convert -w "$size" -h "$size" icons/skies.svg -o "$dir/harbour-skies.png"
done
