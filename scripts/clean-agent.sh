#!/usr/bin/env bash
# Usage: scripts/clean-agent.sh <agent> <story-id>
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <agent> <story-id>" >&2
  exit 2
fi

agent=$1
story_id=$2
if [[ ! "$story_id" =~ ^S[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid story ID: $story_id" >&2
  exit 2
fi

repo_root=$(git rev-parse --show-toplevel)
worktree="$HOME/offroad-wt/$agent-$story_id"
if [[ ! -d "$worktree" ]]; then
  echo "Worktree path does not exist: $worktree" >&2
  exit 1
fi
git -C "$repo_root" worktree remove "$worktree"
echo "Removed worktree $worktree. The branch was kept."
