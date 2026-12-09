#!/usr/bin/env bash
# Zero-dependency non-JS AI crawler readiness check.
# Usage: ./scripts/check-ai-crawlers.sh https://yourdomain.com

set -euo pipefail

TARGET="${1:-}"
if [ -z "$TARGET" ]; then
  echo "Usage: $0 https://yourdomain.com"
  exit 1
fi

AGENTS=(
  "OAI-SearchBot/1.0"
  "ChatGPT-User/1.0"
  "PerplexityBot/1.0"
  "ClaudeBot/1.0"
  "GPTBot/1.0"
)

echo "Checking non-JS HTML & status for: $TARGET"
echo "------------------------------------------------------------"
for ua in "${AGENTS[@]}"; do
  status=$(curl -sL -o /tmp/geo_check_body.html -w "%{http_code}" -A "$ua" --max-time 10 "$TARGET" || echo "ERR")
  h1=$(grep -ioE "<h1[^>]*>[^<]{1,120}" /tmp/geo_check_body.html | head -n 1 | sed "s/<[^>]*>//g" || true)
  bytes=$(wc -c < /tmp/geo_check_body.html | tr -d " ")
  printf "%-20s | HTTP %-4s | %7s bytes | H1: %s\n" "$ua" "$status" "$bytes" "${h1:-<missing or JS-only>}"
done
rm -f /tmp/geo_check_body.html
