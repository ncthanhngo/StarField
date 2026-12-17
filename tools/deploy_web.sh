#!/bin/bash
# Exports the Web build and publishes it to the ERP (ks0, /var/www/farm/), keeping the previous
# build as /var/www/farm.bak-<time>. The loading page (web/shell.html) takes its pictures and
# font from loading/: copied here from the game's own files.
#   tools/deploy_web.sh            export + publish
#   tools/deploy_web.sh --dry-run  export only, into $OUT
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
OUT=${OUT:-$(mktemp -d)/farm}
HOST=${FARM_HOST:-ks0}
DEST=/var/www/farm

mkdir -p "$OUT/loading"
"$GODOT" --headless --path . --export-release "Web" "$OUT/index.html"
cp web/loading/farm.png "$OUT/loading/farm.png"
cp assets/sprites/crops.png "$OUT/loading/crops.png"
cp assets/fonts/be_vietnam_pro_medium.ttf "$OUT/loading/be-vietnam-pro.ttf"
# The release's name: games already open poll it and reload when it changes (main._watch_release).
md5 -q "$OUT/index.pck" 2>/dev/null > "$OUT/version.txt" || md5sum "$OUT/index.pck" | cut -d" " -f1 > "$OUT/version.txt"
echo "exported to $OUT"
[ "${1:-}" = "--dry-run" ] && exit 0

ssh "$HOST" "test -d $DEST && cp -a $DEST $DEST.bak-\$(date +%Y%m%d-%H%M) || true"
rsync -a --delete "$OUT/" "$HOST:$DEST/"
echo "published to $HOST:$DEST"
