#!/usr/bin/env bash
# Checks the agent can commit, push and open a PR.
set -euo pipefail
GD=$(git rev-parse --git-dir)
touch "$GD/.wtest" 2>/dev/null && rm "$GD/.wtest" || { echo "FAIL: git dir not writable: $GD"; exit 1; }
BR=$(git branch --show-current)
[[ "$BR" =~ ^agent/[a-z]+/S[0-9a-z.]+-.+$ ]] || { echo "FAIL: bad branch name: $BR"; exit 1; }
[[ "$BR" != "main" ]] || { echo "FAIL: on main"; exit 1; }
command -v gh >/dev/null || { echo "FAIL: gh not installed"; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "FAIL: gh not logged in"; exit 1; }
git ls-remote --exit-code origin >/dev/null 2>&1 || { echo "FAIL: cannot reach origin (network?)"; exit 1; }
echo "OK: preflight passed"
