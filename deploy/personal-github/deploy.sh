#!/usr/bin/env bash
set -euo pipefail

source_dir="/source"
target_repository="sadsong16-lgtm/mochi-catch"
target_url="https://github.com/${target_repository}.git"
work_dir="/root/publish/mochi-catch"

gh_user="$(gh api user --jq .login)"
if [[ "$gh_user" != "sadsong16-lgtm" ]]; then
  echo "Refusing to publish: sign in as sadsong16-lgtm (current account: $gh_user)." >&2
  exit 1
fi

mkdir -p "$(dirname "$work_dir")"
if [[ ! -d "$work_dir/.git" ]]; then
  git clone --branch main --single-branch "$target_url" "$work_dir"
else
  cd "$work_dir"
  if [[ "$(git remote get-url origin)" != "$target_url" || "$(git branch --show-current)" != "main" ]]; then
    echo "Refusing to publish: the saved deploy checkout has an unexpected remote or branch." >&2
    exit 1
  fi
  if [[ -n "$(git status --porcelain)" ]]; then
    echo "Refusing to publish: the saved deploy checkout has uncommitted changes." >&2
    git status --short
    exit 1
  fi
  git fetch origin main
  git merge --ff-only origin/main
fi

cd "$work_dir"
rsync -a --delete --exclude='/.git/' "$source_dir/" "$work_dir/"
git add --all
if ! git diff --cached --quiet; then
  git config user.name "$(gh api user --jq '.name // .login')"
  user_id="$(gh api user --jq .id)"
  git config user.email "${user_id}+${gh_user}@users.noreply.github.com"
  git commit -m "Deploy latest mochi-catch"
fi

git push origin main
