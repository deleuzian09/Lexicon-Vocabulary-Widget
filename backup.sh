#!/bin/bash
# Saves a dated copy of this folder in Documents/Lexicon Backups. Nothing is deleted.
set -euo pipefail
cd "$(dirname "$0")"
here="$(basename "$PWD")"
dest="$HOME/Documents/Lexicon Backups"
mkdir -p "$dest"
file="$dest/$here-$(date +%Y-%m-%d-%H%M%S).zip"
cd ..
zip -qr "$file" "$here" -x "$here/build/*" "$here/.git/*"
echo "Saved: $file"
