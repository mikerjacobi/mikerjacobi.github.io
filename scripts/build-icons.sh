#!/bin/bash
# Renders the favicons and the link-preview card from scripts/icons/*.html with headless Chrome.
# The card shows `tagline` from _config.yml, so rerun this when the tagline changes.
set -euo pipefail
cd "$(dirname "$0")/.."
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
TMP=$(mktemp -d)
TAGLINE=$(sed -n 's/^tagline: *//p' _config.yml)
sed "s|TAGLINE|$TAGLINE|" scripts/icons/card.html > "$TMP/card.html"
shot() { "$CHROME" --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
  --window-size="$2" --screenshot="$3" "file://$1" >/dev/null 2>&1; }
shot "$PWD/scripts/icons/icon.html" 512,512 "$TMP/icon.png"
shot "$TMP/card.html" 1200,630 assets/social-card.png
sips -z 180 180 "$TMP/icon.png" --out apple-touch-icon.png >/dev/null
sips -z 32 32 "$TMP/icon.png" --out "$TMP/32.png" >/dev/null
ffmpeg -loglevel error -y -i "$TMP/32.png" favicon.ico
rm -rf "$TMP"
ls -l apple-touch-icon.png favicon.ico assets/social-card.png
