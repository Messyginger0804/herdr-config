#!/usr/bin/env bash
# Refresh this snapshot from the live herdr config (Linux), then commit and push it.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="${HERDR_SRC:-$HOME/.config}"
for f in keys.json settings.json installed.json seen.json shared.json; do
  cp "$SRC/herdr-app/$f" "$HERE/herdr-app/$f"
done
for d in layouts themes mods icons frame; do
  rsync -a --delete --exclude node_modules --exclude '*.d.ts' --exclude '*.bak*' --exclude '*.log' --exclude '*.sock' "$SRC/herdr-app/$d/" "$HERE/herdr-app/$d/"
done
cp "$SRC/herdr/config.toml" "$HERE/herdr/config.toml"

cd "$HERE"
git add -A
if git diff --cached --quiet; then
  echo "No changes to sync"
  exit 0
fi

# Light secret guard on the staged diff: report file names only, never values.
TOKEN_RE='(ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|\bsk-[A-Za-z0-9_-]{20,}|xox[bp]-[A-Za-z0-9-]{10,}|BEGIN [A-Z ]*PRIVATE KEY)'
KEY_RE='(token|secret|api_?key)["'"'"' ]*[=:]["'"'"' ]*[A-Za-z0-9_+/=.-]{20,}'
hits=""
while IFS= read -r -d '' f; do
  added="$(git diff --cached -U0 -- "$f" | grep -E '^\+' | grep -vE '^\+\+\+' || true)"
  if printf '%s\n' "$added" | grep -qE "$TOKEN_RE" || printf '%s\n' "$added" | grep -qiE "$KEY_RE"; then
    hits="$hits$f"$'\n'
  fi
done < <(git diff --cached --name-only -z)
if [ -n "$hits" ]; then
  echo "Possible secret found in staged changes; aborting (nothing committed):" >&2
  printf '  %s' "$hits" >&2
  git reset -q
  exit 1
fi

git commit -q -m "Sync herdr config $(date '+%Y-%m-%d %H:%M')"
if ! git push; then
  echo "Push failed; the sync commit is saved locally. Fix the remote and run 'git push'." >&2
  exit 1
fi
echo "Synced and pushed."
