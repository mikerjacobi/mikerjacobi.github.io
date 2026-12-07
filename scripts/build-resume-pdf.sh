#!/usr/bin/env bash
# Regenerates resume.pdf from the /resume/ page (data in _data/resume.yml).
# Builds the site, serves it on a local port, and prints the page to PDF with
# headless Chrome using the print rules in assets/css/site.css.
set -euo pipefail

cd "$(dirname "$0")/.."
export PATH="/opt/homebrew/opt/ruby@3.3/bin:$PATH"
export LANG="${LANG:-en_US.UTF-8}"

CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
PORT="${PORT:-4011}"

bundle exec jekyll build --quiet

python3 -m http.server "$PORT" --bind 127.0.0.1 --directory _site >/dev/null 2>&1 &
SERVER=$!
trap 'kill $SERVER 2>/dev/null || true' EXIT

ready=""
for _ in $(seq 1 50); do
  if curl -sf "http://127.0.0.1:$PORT/resume/" >/dev/null; then ready=1; break; fi
  sleep 0.1
done
[ -n "$ready" ] || { echo "Local server did not start on port $PORT" >&2; exit 1; }

OUT="$(mktemp -d)/resume.pdf"
"$CHROME" --headless=new --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$OUT" "http://127.0.0.1:$PORT/resume/" >/dev/null 2>&1 || true
[ -s "$OUT" ] || { echo "Chrome did not produce a PDF" >&2; exit 1; }

mv "$OUT" resume.pdf
echo "Wrote resume.pdf ($(du -h resume.pdf | cut -f1))"
