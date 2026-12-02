#!/usr/bin/env bash
# Publish one day of the 12-day skill drop: bash scripts/publish-day.sh <day>
#
# Brings that day's skill back from SRC (the last commit that had all 12),
# adds its row to the README table, updates the plugin descriptions, bumps the
# plugin version and rebuilds the zips. It does not commit or push.
# Day 12 also restores the full "all 12" README and descriptions from SRC.
# Running it for a day that's already published changes nothing.
set -euo pipefail

SRC=00f1096d9dda4accf1a419742df43aad15284c20
day="${1:?usage: publish-day.sh <day 2-12>}"
[[ "$day" =~ ^([2-9]|1[0-2])$ ]] || { echo "day must be 2 to 12" >&2; exit 2; }

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
plugin=plugins/vibe-coder-skills

git cat-file -e "$SRC^{commit}" 2>/dev/null || git fetch -q --depth=1 origin "$SRC"

row="$(git show "$SRC:README.md" | grep -E "^\| $day \| ")"
name="$(echo "$row" | awk -F'|' '{gsub(/ /,"",$3); print $3}')"
[ -n "$name" ] || { echo "no README row for day $day at $SRC" >&2; exit 1; }

if [ -d "$plugin/skills/$name" ]; then
  echo "day $day ($name) is already published; nothing to do"
  exit 0
fi

# Days must go out in order, so the README table stays in order.
prev=$((day - 1))
grep -qE "^\| $prev \| " README.md || { echo "day $prev isn't published yet; publish it first" >&2; exit 1; }

git checkout "$SRC" -- "$plugin/skills/$name"
if [ "$name" = "review-my-changes" ]; then
  git checkout "$SRC" -- "$plugin/agents/change-reviewer.md"
fi

if [ "$day" = "12" ]; then
  git checkout "$SRC" -- README.md .claude-plugin/marketplace.json
fi

DAY="$day" ROW="$row" SRC="$SRC" python3 - <<'EOF'
import json, os, re, subprocess

day, row, src = int(os.environ["DAY"]), os.environ["ROW"], os.environ["SRC"]
plugin_json = "plugins/vibe-coder-skills/.claude-plugin/plugin.json"
market_json = ".claude-plugin/marketplace.json"

# README: insert this day's row after the previous day's row.
if day < 12:
    lines = open("README.md").read().split("\n")
    prev = next(i for i, l in enumerate(lines) if l.startswith(f"| {day - 1} | "))
    lines.insert(prev + 1, row)
    open("README.md", "w").write("\n".join(lines))

# Names released so far, in day order, from the README table.
names = re.findall(r"^\| \d+ \| ([a-z-]+) \|", open("README.md").read(), re.M)

if day == 12:
    desc = json.loads(subprocess.check_output(["git", "show", f"{src}:{plugin_json}"]))["description"]
else:
    desc = "Free checks for apps built with AI tools, one a day for 12 days. Out so far: " + ", ".join(names) + "."

p = json.load(open(plugin_json))
major, minor, patch = (int(x) for x in p["version"].split("."))
p["version"] = f"{major}.{minor}.{patch + 1}"
p["description"] = desc
open(plugin_json, "w").write(json.dumps(p, indent=2) + "\n")

if day < 12:
    m = json.load(open(market_json))
    m["plugins"][0]["description"] = desc
    open(market_json, "w").write(json.dumps(m, indent=2) + "\n")

print(f"plugin version {p['version']}")
EOF

bash scripts/build-zips.sh >/dev/null

# build-zips.sh rewrites every zip. Keep only the ones whose contents changed.
for z in downloads/*.zip; do
  base="$(basename "$z" .zip)"
  case "$base" in
    "$name" | all-skills | vibe-coder-skills-plugin) ;;
    *) git checkout -q -- "$z" 2>/dev/null || true ;;
  esac
done

echo "day $day ($name) is ready to commit"
