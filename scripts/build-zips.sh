#!/usr/bin/env bash
# Rebuild the downloadable zips in downloads/. Run from anywhere: bash scripts/build-zips.sh
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
plugin="$root/plugins/vibe-coder-skills"
out="$root/downloads"

mkdir -p "$out"
# claude-duet-handoff.zip isn't built from the plugin, so keep it.
find "$out" -name '*.zip' ! -name 'claude-duet-handoff.zip' -delete

for dir in "$plugin"/skills/*/; do
  name="$(basename "$dir")"
  (cd "$plugin/skills" && zip -qrX "$out/$name.zip" "$name" -x '*.DS_Store')
  echo "downloads/$name.zip"
done

(cd "$plugin" && zip -qrX "$out/vibe-coder-skills-plugin.zip" .claude-plugin $(ls -d agents 2>/dev/null) skills -x '*.DS_Store')
echo "downloads/vibe-coder-skills-plugin.zip"

(cd "$plugin" && zip -qrX "$out/all-skills.zip" skills -x '*.DS_Store')
echo "downloads/all-skills.zip"
