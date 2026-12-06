#!/bin/sh
# Copy every font from the fonts repo into ~/Library/Fonts when it's new or changed.
set -e
src="$HOME/.local/share/fonts"
dest="$HOME/Library/Fonts"
[ -d "$src" ] || exit 0
mkdir -p "$dest"
find "$src" -type f \( -iname '*.ttf' -o -iname '*.otf' \) | while IFS= read -r font; do
  target="$dest/$(basename "$font")"
  cmp -s "$font" "$target" || cp "$font" "$target"
done
