#!/usr/bin/env bash

# 必要: Bash 4以上、curl、Python 3
set -u

INTERVAL=10  # 更新間隔（秒）
SPEED=0.01   # 行を流す間隔（秒）

feeds=(
  'https://news.google.com/rss?hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=日本&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=世界&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=テクノロジー&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=経済&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=ウイルス&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=健康&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=virus&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=health&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=technology&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=economy&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=world&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=war&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=bitcoin&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=ai&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=hdd&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=ssd&hl=ja&gl=JP&ceid=JP:ja'
  'https://news.google.com/rss/search?q=ram&hl=ja&gl=JP&ceid=JP:ja'
)

declare -A seen

tmp=$(mktemp) || exit 1
trap 'rm -f -- "$tmp"' EXIT
trap 'exit 130' INT TERM

while :; do
  printf '\n=== news sync: %s ===\n' "$(date '+%Y-%m-%d %H:%M:%S')"

  for feed in "${feeds[@]}"; do
    if ! curl --fail --silent --show-error --location \
      --max-time 20 --get --globoff --output "$tmp" "$feed"; then
      printf '取得失敗: %s\n' "$feed" >&2
      continue
    fi

    if ! articles=$(python3 - "$tmp" <<'PY'
import re
import sys
import xml.etree.ElementTree as ET

try:
    root = ET.parse(sys.argv[1]).getroot()
except (ET.ParseError, OSError) as exc:
    print(f"RSSの解析に失敗: {exc}", file=sys.stderr)
    sys.exit(1)

def clean(text):
    return re.sub(r"[\x00-\x1f\x7f-\x9f]+", " ", text or "").strip()

for item in root.findall("./channel/item"):
    title = clean(item.findtext("title"))
    link = clean(item.findtext("link"))
    if title and link:
        print(f"{link}\t{title}")
PY
    ); then
      continue
    fi

    while IFS=$'\t' read -r link title; do
      [[ -n "$link" && -n "$title" ]] || continue
      [[ -v "seen[$link]" ]] && continue
      seen["$link"]=1

      printf '%s\n' "$title"
      sleep "$SPEED"
    done <<< "$articles"
  done

  printf '=== 次の更新まで %s 秒。終了: Ctrl+C ===\n' "$INTERVAL"
  sleep "$INTERVAL"
done