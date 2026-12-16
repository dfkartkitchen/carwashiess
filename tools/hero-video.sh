#!/bin/sh
# Car Washiess – video úvodu z původního videa: H.264 bez zvuku, 30 snímků/s, zrychlené 2,5× (SPEED),
# počítač 1920 px a mobil (výřez na střed 1480 × 1080, zmenšený na 900 px, lehčí kvůli načítání na mobilních datech).
# Použití: sh tools/hero-video.sh vstup.mp4 video/hero-N
# Pak v administraci (Úvod) nastavte obě videa na nové soubory. Vždy novou složku: prohlížeče si videa ukládají na rok.
set -e
IN="$1"; OUT="$2"
[ -f "$IN" ] && [ -n "$OUT" ] || { echo "Použití: sh tools/hero-video.sh vstup.mp4 video/hero-N"; exit 1; }
mkdir -p "$OUT"
SPEED="${SPEED:-2.5}"   # zrychlení oproti původnímu videu (15 s → 6 s)
X264="-c:v libx264 -preset slow -crf 20 -profile:v main -tune film -g 15 -refs 3 -an -movflags +faststart"   # Main kvůli starším zařízením
ffmpeg -v error -y -i "$IN" -vf "setpts=PTS/$SPEED,scale=1920:-2,fps=30,format=yuv420p" $X264 -level:v 4.0 -maxrate 6M -bufsize 12M "$OUT/uvod-1920.mp4"
ffmpeg -v error -y -i "$IN" -vf "setpts=PTS/$SPEED,scale=1920:-2,crop=1480:1080:220:0,scale=900:-2,fps=30,format=yuv420p" $X264 -level:v 3.1 -crf 28 -maxrate 2.2M -bufsize 4.4M "$OUT/uvod-mobil-900.mp4"
# záložní snímky (když se video na zařízení nespustí): ve středu kapitol a na konci
mkdir -p img/hero-fallback; i=0
for t in 0.8 2.6 4.33 5.95; do i=$((i+1))
  ffmpeg -v error -y -ss $t -i "$OUT/uvod-1920.mp4" -frames:v 1 -vf scale=1600:-2 -c:v libwebp -quality 78 "img/hero-fallback/pc-$i.webp"
  ffmpeg -v error -y -ss $t -i "$OUT/uvod-mobil-900.mp4" -frames:v 1 -c:v libwebp -quality 78 "img/hero-fallback/mobil-$i.webp"
done
echo "Pozor: snímky v img/hero-fallback mají stejná jména – při výměně je přejmenujte (nová složka) a upravte HERO_STILLS v src/render.js."
echo "Hotovo: $OUT ($(du -sh "$OUT" | cut -f1))"
