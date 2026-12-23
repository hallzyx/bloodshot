#!/usr/bin/env bash
# Deliberately leave publication and tag creation for the repository owner.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(bash tools/version.sh)
file="Bloodshot-Setup-$version-x64.exe"
notes="docs/releases/$version.md"
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
target=$(git rev-parse HEAD)
if [[ -n $(git status --porcelain) || $target != "$(gh api "repos/$repo/commits/main" --jq .sha)" ]]; then
  echo "A clean checkout of the pushed main commit is required." >&2
  exit 1
fi
if [[ ! -s $notes || ! -s build/$file || ! -s build/$file.sha256 ]]; then
  echo "Missing release notes, installer or checksum for $version." >&2
  exit 1
fi
(cd build && sha256sum "$file" | cmp - "$file.sha256")
existing=$(gh api --paginate "repos/$repo/releases" --jq '.[].tag_name')
if grep -Fxq "v$version" <<<"$existing"; then
  echo "A release or draft for v$version already exists." >&2
  exit 1
fi
gh release create "v$version" --repo "$repo" --draft --prerelease --target "$target" \
  --title "Bloodshot $version — Windows x64" --notes-file "$notes" \
  "build/$file" "build/$file.sha256"
