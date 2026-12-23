#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
blood --version | grep -F 'blood 0.0.19 '
bash tools/assets.sh
for path in camera tools/smoke; do cp src/memory.blood "$path/src/"; done
blood check
blood test
blood lint
build() {
  local dir="$1" name="$2" entry="$3" out="$PWD/build/$2"
  shift 3
  (cd "$dir" && blood check && blood lint && blood build "$entry" --target x86_64-pc-windows-msvc --emit-ir -o "$out" "$@")
  bash tools/link.sh "$name"
}
build . app bloodshot.main
build camera cam bloodshot --emit cdylib
build tools/smoke smoke bloodshot.main

mkdir -p dist/docs
cp docs/studio.png docs/code-signing.md dist/docs/
cp README.md LICENSE dist/
bloodroot=${BLOOD_ROOT:-$(dirname "$(command -v blood)")}
cp "$bloodroot/LICENSE" dist/notices/BLOOD-LICENSE
cp "$bloodroot"/{THIRD-PARTY-NOTICES.md,UNICODE-LICENSE.txt} dist/notices/
cp notices/* dist/notices/
(cd dist && zip -q -FS -r ../build/Bloodshot-win64.zip Bloodshot.exe BloodshotCamera.dll README.md LICENSE docs/studio.png docs/code-signing.md onnxruntime.dll palm_detection_mediapipe.onnx handpose_estimation_mediapipe.onnx notices)
unzip -p build/Bloodshot-win64.zip LICENSE | cmp - LICENSE
sha256sum build/Bloodshot-win64.zip
