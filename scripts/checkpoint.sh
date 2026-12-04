#!/usr/bin/env bash
set -euo pipefail

# Create and publish a reversible annotated checkpoint.
# Usage: scripts/checkpoint.sh <checkpoint-name> [commit-message]

name="${1:-}"
message="${2:-Checkpoint ${name}}"
if [[ -z "$name" ]]; then
  echo "usage: $0 <checkpoint-name> [commit-message]" >&2
  exit 2
fi
if [[ ! "$name" =~ ^[0-9A-Za-z][0-9A-Za-z._-]*$ ]]; then
  echo "checkpoint name contains unsupported characters: $name" >&2
  exit 2
fi

repo_root="$(git rev-parse --show-toplevel)"
cd "$repo_root"
branch="$(git branch --show-current)"
if [[ -z "$branch" ]]; then
  echo "refusing to checkpoint a detached HEAD" >&2
  exit 1
fi
if [[ -n "$(git status --porcelain)" ]]; then
  echo "refusing to checkpoint a dirty working tree; review or commit changes first" >&2
  git status --short >&2
  exit 1
fi

git diff --check

tag="checkpoint-${name}"
if git rev-parse -q --verify "refs/tags/${tag}" >/dev/null; then
  echo "tag already exists locally: ${tag}" >&2
  exit 1
fi

printf 'Creating checkpoint on %s: %s\n' "$branch" "$tag"
git commit --allow-empty -m "$message" -m "Checkpoint created by the project operations workflow."
git tag -a "$tag" -m "$message"
git push origin "$branch"
git push origin "$tag"
printf 'Published %s at %s\n' "$tag" "$(git rev-parse --short HEAD)"
