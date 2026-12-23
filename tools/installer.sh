#!/usr/bin/env bash
# Compile using Inno Setup 7 x64 inside the Wine prefix used for packaging.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(bash tools/version.sh)
file="Bloodshot-Setup-$version-x64.exe"
compiler=$(printenv ISCC || echo 'C:\Inno\ISCC.exe')
stage=$(mktemp -d "$PWD/build/setup.XXXXXXXX")
trap 'rmdir "$stage" 2>/dev/null || true' EXIT
output="Z:${stage//\//\\}"
"${WINELOADER:-wine}" "$compiler" "/O$output" 'windows\setup.iss'
mv "$stage/$file" build/
(cd build && sha256sum "$file" | tee "$file.sha256")
