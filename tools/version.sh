#!/usr/bin/env bash
# One source of truth for the app, camera, installer and release assets.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(sed -nE 's/^[[:space:]]*version: "([^"]+)".*/\1/p' package.blood)
if ! [[ $version =~ ^(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})\.(0|[1-9][0-9]{0,4})$ ]]; then
  echo 'Expected a single numeric major.minor.patch in package.blood' >&2
  exit 1
fi
for component in ${version//./ }; do
  if ((component > 65535)); then echo "Windows version component out of range" >&2; exit 1; fi
done
echo "$version"
