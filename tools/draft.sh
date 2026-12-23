#!/usr/bin/env bash
# Never attach local unsigned builds. The signing workflow populates this draft.
set -euo pipefail
cd "$(dirname "$0")/.."
version=$(bash tools/version.sh)
notes="docs/releases/$version.md"
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
target=$(git rev-parse HEAD)
if [[ -n $(git status --porcelain) || $target != "$(gh api "repos/$repo/commits/main" --jq .sha)" ]]; then
  echo "A clean checkout of the pushed main commit is required." >&2
  exit 1
fi
test -s "$notes"
existing=$(gh api --paginate "repos/$repo/releases" --jq '.[].tag_name')
if grep -Fxq "v$version" <<<"$existing"; then
  echo "A release or draft for v$version already exists." >&2
  exit 1
fi
gh release create "v$version" --repo "$repo" --draft --prerelease --target "$target" \
  --title "Bloodshot $version — ARROZ TEK · Windows x64" --notes-file "$notes"
