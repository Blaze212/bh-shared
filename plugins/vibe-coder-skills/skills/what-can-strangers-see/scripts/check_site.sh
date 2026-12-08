#!/usr/bin/env bash
# Read-only look at a site's public code and headers.
# Usage: bash check_site.sh https://example.com [https://example.com/login ...]
# The first address is the home page. Run it from an empty folder outside your project.
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: bash check_site.sh https://your-site.com [other pages on the same site...]" >&2
  exit 1
fi

out="bundle-check"
max_files=30
ua="Mozilla/5.0 (bundle-check skill; read-only)"
home="${1%/}"

host_of() { printf '%s' "$1" | sed -E 's#^https?://([^/:]+).*#\1#; s#^www\.##'; }
origin_of() { printf '%s' "$1" | sed -E 's#^(https?://[^/]+).*#\1#'; }
dir_of() { printf '%s' "$1" | sed -E 's#\?.*##; s#[^/]*$##'; }

site_host=$(host_of "$home")

rm -rf "$out/pages" "$out/js"
mkdir -p "$out/pages" "$out/js"
: > "$out/fetched.txt"
: > "$out/js/index.txt"

resolve() {
  local base="$1" src="$2"
  case "$src" in
    http://*|https://*) printf '%s' "$src" ;;
    //*) printf 'https:%s' "$src" ;;
    /*) printf '%s%s' "$(origin_of "$base")" "$src" ;;
    *) printf '%s%s' "$(dir_of "$base")" "${src#./}" ;;
  esac
}

count=0
fetch_js() {
  local full="$1" name
  if [[ "$(host_of "$full")" != "$site_host" ]]; then
    echo "skip (other site): $full"
    return 0
  fi
  if grep -qxF "$full" "$out/fetched.txt"; then
    return 0
  fi
  if [[ $count -ge $max_files ]]; then
    echo "skip (limit of $max_files files reached): $full"
    return 0
  fi
  count=$((count + 1))
  echo "$full" >> "$out/fetched.txt"
  name=$(printf '%03d' "$count")
  if curl -sS -L -A "$ua" -o "$out/js/$name.js" "$full"; then
    echo "$name.js <- $full"
    echo "$name.js $full" >> "$out/js/index.txt"
  fi
  sleep 0.3
}

scripts_in_html() {
  grep -oiE "<script[^>]+src=(\"[^\"]+\"|'[^']+'|[^ >]+)" "$1" | sed -E "s/.*[sS][rR][cC]=//; s/^[\"']//; s/[\"']$//" || true
  grep -oiE "<link[^>]+rel=[\"']?modulepreload[^>]*>" "$1" | grep -oiE "href=(\"[^\"]+\"|'[^']+')" | sed -E 's/^href=.//; s/.$//' || true
}

page_no=0
for page in "$@"; do
  page_no=$((page_no + 1))
  p=$(printf '%02d' "$page_no")
  echo "== Response headers for $page"
  curl -sS -L -A "$ua" -D "$out/pages/$p-headers.txt" -o "$out/pages/$p.html" "$page"
  echo "$p $page" >> "$out/pages/index.txt"
  cat "$out/pages/$p-headers.txt"
  echo "== Script files $page loads"
  while IFS= read -r src; do
    [[ -z "$src" ]] && continue
    fetch_js "$(resolve "$page" "$src")"
  done < <(scripts_in_html "$out/pages/$p.html" | sort -u)
  echo
done

echo "== Script files that code loads later (one level)"
cp "$out/js/index.txt" "$out/js/first-pass.txt"
while IFS=' ' read -r name parent; do
  while IFS= read -r src; do
    fetch_js "$(resolve "$parent" "$src")"
  done < <(grep -oE "[\"'\`][A-Za-z0-9_./-]+\.m?js[\"'\`?]" "$out/js/$name" 2>/dev/null | sed -E "s/^.//; s/.$//" | grep -vE '^(https?:)?//' | sort -u || true)
done < "$out/js/first-pass.txt"
rm -f "$out/js/first-pass.txt"
echo

echo "== Does plain http redirect to https?"
http_host=$(printf '%s' "$home" | sed -E 's#^https?://([^/]+).*#\1#')
curl -sS -A "$ua" -o /dev/null -w "http://$http_host/ -> %{http_code} %{redirect_url}\n" "http://$http_host/" || echo "http request failed"
echo

files=("$out"/pages/*.html)
if compgen -G "$out/js/*.js" > /dev/null; then
  files+=("$out"/js/*.js)
fi

echo "== Possible secrets (values cut short)"
keys='sk_[a-z]+_[A-Za-z0-9]+|rk_live_[A-Za-z0-9]+|pk_(live|test)_[A-Za-z0-9]+|sk-ant-[A-Za-z0-9_-]{10,}|sk-[A-Za-z0-9_-]{20,}|AIza[0-9A-Za-z_-]{35}|AKIA[0-9A-Z]{16}|ghp_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}|-----BEGIN [A-Z ]*PRIVATE KEY-----'
grep -oHE "(^|[^A-Za-z0-9_-])($keys)" "${files[@]}" 2>/dev/null \
  | awk '{ i=index($0,":"); f=substr($0,1,i-1); v=substr($0,i+1); sub(/^[^A-Za-z0-9-]/,"",v); if (length(v) > 14) v=substr(v,1,6)"..."substr(v,length(v)-3); print f": "v }' \
  | sort -u | head -100 || true
echo

echo "== Supabase and other JWT keys: who they act as"
while IFS= read -r jwt; do
  [[ -z "$jwt" ]] && continue
  body=$(printf '%s' "$jwt" | cut -d. -f2 | tr '_-' '/+')
  while (( ${#body} % 4 )); do body="$body="; done
  role=$(printf '%s' "$body" | { base64 -d 2>/dev/null || base64 -D 2>/dev/null || true; } | grep -oE '"role" *: *"[^"]+"' || true)
  echo "${jwt:0:6}...${jwt: -4}: ${role:-no role field}"
done < <(grep -ohE 'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}' "${files[@]}" 2>/dev/null | sort -u || true)
echo

echo "== Email addresses"
grep -oHE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' "${files[@]}" 2>/dev/null \
  | grep -viE '\.(png|jpe?g|gif|svg|webp|avif|ico|css|js)$' | sort -u | head -50 || true
echo

echo "Saved to ./$out (pages/index.txt and js/index.txt say which address each file came from)."
echo "Full values are in those files: don't share or commit them, and delete the folder when you're done."
