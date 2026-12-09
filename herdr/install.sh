#!/bin/sh
# Symlinks this folder's files into ~/.config. Existing real files are moved aside to *.bak.
set -e
D=$(cd "$(dirname "$0")" && pwd)
link() { mkdir -p "$(dirname "$2")"; [ -e "$2" ] && [ ! -L "$2" ] && mv "$2" "$2.bak"; ln -sfn "$1" "$2"; }
link "$D/herdr/config.toml" ~/.config/herdr/config.toml
link "$D/herdr/plugins/config" ~/.config/herdr/plugins/config
for f in settings.json keys.json layouts/main-skillshare.json; do link "$D/herdr-app/$f" ~/.config/herdr-app/$f; done
for m in "$D"/herdr-app/mods/*/; do m=$(basename "$m"); link "$D/herdr-app/mods/$m" ~/.config/herdr-app/mods/$m; done
