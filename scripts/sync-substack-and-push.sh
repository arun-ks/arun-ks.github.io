#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cache_file="src/data/substack-posts.json"
# Keep scheduled content refreshes attributed to the GitHub profile, regardless of
# the Git identity configured globally on this Windows/Cygwin installation.
github_commit_name="arun-ks"
github_commit_email="5348367+arun-ks@users.noreply.github.com"

echo ""
echo Latest tile before sync: `cat src/data/substack-posts.json | jq ".[0].title"`

cd "$repo_root"

if [[ "$(git branch --show-current)" != "main" ]]; then
  echo "Substack sync must run from the main branch." >&2
  exit 1
fi

if ! git diff --quiet -- "$cache_file" || ! git diff --cached --quiet -- "$cache_file"; then
  echo "$cache_file already has local changes; refusing to overwrite them." >&2
  exit 1
fi

git pull --ff-only origin main

SUBSTACK_SYNC_STRICT=true npm run sync:writing

if git diff --quiet -- "$cache_file"; then
  echo "Substack article cache is already current."
  exit 0
fi


echo ""
echo Latest tile after sync: `cat src/data/substack-posts.json | jq ".[0].title"`

npm test
git add -- "$cache_file"
echo "Committing as ${github_commit_name} <${github_commit_email}>"
git -c user.name="$github_commit_name" -c user.email="$github_commit_email" \
  commit -m "Refresh Substack article cache"
git push origin main

