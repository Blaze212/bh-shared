#!/usr/bin/env bash
# Read-only look at a site's public code and headers. Usage: bash check_site.sh https://example.com
set -euo pipefail

url="${1:-}"
if [[ -z "$url" ]]; then
  echo "Usage: bash check_site.sh https://your-site.com" >&2
  exit 1
fi
url="${url%/}"
origin=$(printf '%s' "$url" | sed -E 's#^(https?://[^/]+).*#\1#')
out="bundle-check"
mkdir -p "$out/js"

ua="Mozilla/5.0 (bundle-check skill; read-only)"

echo "== Response headers for $url"
curl -sS -L -A "$ua" -D "$out/headers.txt" -o "$out/index.html" "$url"
cat "$out/headers.txt"

echo
echo "== Script files the page loads"
grep -oE '<script[^>]+src="[^"]+"' "$out/index.html" | sed -E 's/.*src="([^"]+)"/\1/' | sort -u > "$out/scripts.txt" || true
grep -oE '<link[^>]+rel="modulepreload"[^>]+href="[^"]+"' "$out/index.html" | sed -E 's/.*href="([^"]+)"/\1/' >> "$out/scripts.txt" || true
sort -u -o "$out/scripts.txt" "$out/scripts.txt"

count=0
while IFS= read -r src; do
  [[ -z "$src" ]] && continue
  case "$src" in
    http*) full="$src" ;;
    //*) full="https:$src" ;;
    /*) full="$origin$src" ;;
    *) full="$url/$src" ;;
  esac
  case "$full" in
    "$origin"*) ;;
    *) echo "skip (other site): $full"; continue ;;
  esac
  count=$((count + 1))
  [[ $count -gt 40 ]] && { echo "Stopping at 40 files."; break; }
  name=$(printf '%03d' "$count")
  curl -sS -L -A "$ua" -o "$out/js/$name.js" "$full" && echo "$name.js <- $full"
  sleep 0.3
done < "$out/scripts.txt"

echo
echo "== Possible secrets and emails (values cut short)"
patterns='sk_live_[A-Za-z0-9]+|rk_live_[A-Za-z0-9]+|sk_test_[A-Za-z0-9]+|pk_(live|test)_[A-Za-z0-9]+|sk-ant-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
grep -oHE "$patterns" "$out/index.html" "$out"/js/*.js 2>/dev/null \
  | awk -F: '{ v=$2; for (i=3;i<=NF;i++) v=v":"$i; if (length(v) > 14 && v !~ /@/) v=substr(v,1,6)"..."substr(v,length(v)-3); print $1": "v }' \
  | sort -u | head -100 || true

echo
echo "Saved to ./$out. Full values are in those files: don't share or commit them."
