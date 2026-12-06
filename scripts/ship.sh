#!/usr/bin/env bash
# Usage: scripts/ship.sh
set -euo pipefail

repo_root=$(git rev-parse --show-toplevel)
branch=$(git -C "$repo_root" branch --show-current)

if [[ "$branch" == "main" || "$branch" == "master" || ! "$branch" =~ ^agent/[^/]+/S[0-9]+\.[0-9]+-.+ ]]; then
  echo "Run this from your own agent/<agent>/<story-id>-<slug> branch." >&2
  exit 1
fi

git -C "$repo_root" fetch origin
git -C "$repo_root" rebase origin/main
npm test
git -C "$repo_root" push -u origin "$branch"
gh pr create --template .github/pull_request_template.md
