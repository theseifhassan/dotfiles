#!/bin/sh
# Plugin casks (droidcam-obs) install into /Library; OBS loads plugins from
# the user folder, so mirror them there.
src="/Library/Application Support/obs-studio/plugins"
dest="$HOME/Library/Application Support/obs-studio/plugins"
[ -d "$src" ] || exit 0
mkdir -p "$dest"
for plugin in "$src"/*; do
  [ -e "$plugin" ] || continue
  rsync -a --delete "$plugin/" "$dest/$(basename "$plugin")/"
done
