#!/usr/bin/env bash
# Refresh this snapshot from the live herdr config (Linux). Does not commit or push.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HOME/.config"
for f in keys.json settings.json installed.json seen.json shared.json; do
  cp "$SRC/herdr-app/$f" "$HERE/herdr-app/$f"
done
for d in layouts themes mods icons frame; do
  rsync -a --delete --exclude node_modules --exclude '*.d.ts' --exclude '*.bak*' --exclude '*.log' --exclude '*.sock' "$SRC/herdr-app/$d/" "$HERE/herdr-app/$d/"
done
cp "$SRC/herdr/config.toml" "$HERE/herdr/config.toml"
echo "Snapshot refreshed. Review with git status/diff, then commit."
