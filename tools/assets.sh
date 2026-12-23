#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/assets dist/notices
cd build/assets
fetch() {
  [[ -f "$1" ]] || curl -fsSL --retry 2 "$2" -o "$1"
  echo "$3  $1" | sha256sum -c -
}
ort=onnxruntime-win-x64-1.22.0
fetch ort.zip "https://github.com/microsoft/onnxruntime/releases/download/v1.22.0/$ort.zip" 174c616efc0271194488642a72f1a514e01487da4dfe84c49296d66e40ebe0da
unzip -oq ort.zip "$ort/lib/onnxruntime.dll" "$ort/lib/onnxruntime.lib" "$ort/LICENSE" "$ort/ThirdPartyNotices.txt"
out=../../dist
cp "$ort"/lib/onnxruntime.{lib,dll} "$out/"
cp "$ort/LICENSE" "$out/notices/ONNX-LICENSE"
cp "$ort/ThirdPartyNotices.txt" "$out/notices/ONNX-NOTICES.txt"
zoo=opencv/opencv_zoo/48b10fa505aeb51fbd127fc60a5c660040e823b7/models
model() {
  fetch "$1.onnx" "https://media.githubusercontent.com/media/$zoo/$1/${1}_2023feb.onnx" "$2"
  fetch "$1.LICENSE" "https://raw.githubusercontent.com/$zoo/$1/LICENSE" "$3"
  cp "$1.onnx" "$out/"
  cp "$1.LICENSE" "$out/notices/"
}
model palm_detection_mediapipe 78ff51c38496b7fc8b8ebdb6cc8c1abb02fa6c38427c6848254cdaba57fcce7c cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30
model handpose_estimation_mediapipe db0898ae717b76b075d9bf563af315b29562e11f8df5027a1ef07b02bef6d81c 58d1e17ffe5109a7ae296caafcadfdbe6a7d176f0bc4ab01e12a689b0499d8bd
