#!/usr/bin/env bash
# Usage: scripts/new-agent.sh <agent> <story-id> <slug>
set -euo pipefail

if [[ $# -ne 3 ]]; then
  echo "Usage: $0 <agent> <story-id> <slug>" >&2
  exit 2
fi

agent=$1
story_id=$2
slug=$3
repo_root=$(git rev-parse --show-toplevel)
worktree_root="$HOME/offroad-wt"
worktree="$worktree_root/$agent-$story_id"
branch="agent/$agent/$story_id-$slug"

if [[ ! "$story_id" =~ ^S[0-9]+\.[0-9]+$ ]]; then
  echo "Invalid story ID: $story_id" >&2
  exit 2
fi
if [[ ! -f "$repo_root/STORIES.md" ]] || ! rg -q "^### $story_id " "$repo_root/STORIES.md"; then
  echo "Story $story_id was not found in STORIES.md" >&2
  exit 1
fi
if [[ -e "$worktree" ]]; then
  echo "Worktree path already exists: $worktree" >&2
  exit 1
fi

git -C "$repo_root" fetch origin
echo "Review $story_id in STORIES.md and verify its Depends on stories are merged before coding."
mkdir -p "$worktree_root"
git -C "$repo_root" worktree add -b "$branch" "$worktree" origin/main
echo "Created $worktree on $branch"
