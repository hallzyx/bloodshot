#!/usr/bin/env bash
# Native Linux x86-64 vision-only benchmark. Run tools/assets.sh first.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/bench/src
cp package.blood build/bench/
cp src/{memory,ink,vision,reach,tip,shapes}.blood tools/probe.blood build/bench/src/
cp dist/*.onnx build/bench/
cd build/bench
if [[ ! -e linux.tgz ]]; then
  curl -fsSL https://github.com/microsoft/onnxruntime/releases/download/v1.22.0/onnxruntime-linux-x64-1.22.0.tgz -o linux.tgz
fi
if [[ ! -e hand.jpg ]]; then
  curl -fsSL https://storage.googleapis.com/mediapipe-assets/right_hands.jpg -o hand.jpg
fi
if [[ ! -e pointing_up.jpg ]]; then
  curl -fsSL https://storage.googleapis.com/mediapipe-assets/pointing_up.jpg -o pointing_up.jpg
fi
sha256sum -c <<'SUMS'
ecf8ca2611d08fa25948a4fc10710af9120e88243a54da6356bacea17ff3e36e  pointing_up.jpg
8344d55f93d5bc5021ce342db50f62079daf39aaafb5d311a451846228be49b3  linux.tgz
4b5134daa4cb60465535239535f9f74c2842aba3aa5fd30bf04ef5678f93d87f  hand.jpg
SUMS
tar -xzf linux.tgz
ffmpeg -loglevel error -y -i hand.jpg -vf 'scale=420:-2,pad=640:480:(ow-iw)/2:(oh-ih)/2:white' -pix_fmt bgra -f rawvideo hand.bgra
ffmpeg -loglevel error -y -i pointing_up.jpg -vf scale=236:248 -pix_fmt bgra -f rawvideo pointing.bgra
blood build bloodshot.main --release -o probe
LD_LIBRARY_PATH="$PWD/onnxruntime-linux-x64-1.22.0/lib:${LD_LIBRARY_PATH:-}" stdbuf -oL ./probe
