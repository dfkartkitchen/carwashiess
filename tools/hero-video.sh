#!/bin/sh
# Car Washiess – video úvodu z původního videa: H.264 bez zvuku, 30 snímků/s, zrychlené 2,5× (SPEED),
# počítač 1920 px a mobil (výřez na střed 1480 × 1080, zmenšený na 1080 px).
# Použití: sh tools/hero-video.sh vstup.mp4 video/hero-N
# Pak v administraci (Úvod) nastavte obě videa na nové soubory. Vždy novou složku: prohlížeče si videa ukládají na rok.
set -e
IN="$1"; OUT="$2"
[ -f "$IN" ] && [ -n "$OUT" ] || { echo "Použití: sh tools/hero-video.sh vstup.mp4 video/hero-N"; exit 1; }
mkdir -p "$OUT"
SPEED="${SPEED:-2.5}"   # zrychlení oproti původnímu videu (15 s → 6 s)
X264="-c:v libx264 -preset slow -crf 23 -profile:v high -tune film -g 30 -an -movflags +faststart"
ffmpeg -v error -y -i "$IN" -vf "setpts=PTS/$SPEED,scale=1920:-2,fps=30,format=yuv420p" $X264 "$OUT/uvod-1920.mp4"
ffmpeg -v error -y -i "$IN" -vf "setpts=PTS/$SPEED,scale=1920:-2,crop=1480:1080:220:0,scale=1080:-2,fps=30,format=yuv420p" $X264 "$OUT/uvod-mobil-1080.mp4"
echo "Hotovo: $OUT ($(du -sh "$OUT" | cut -f1))"
