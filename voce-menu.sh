#!/bin/bash
# Voce nel menù delle applicazioni per la copia compilata qui, solo per
# l'utente. «voce-menu.sh togli» la rimuove. Non cambia il browser predefinito.
set -e
R=$(cd "$(dirname "$0")" && pwd)
D=${XDG_DATA_HOME:-$HOME/.local/share}
N=rootitanium-desktop
if [ "$1" = togli ]; then
  rm -f "$D/applications/$N.desktop" "$D"/icons/hicolor/*/apps/$N.png
else
  for f in "$R"/dati/icone/*.png; do
    install -Dm644 "$f" "$D/icons/hicolor/$(basename "$f" .png)/apps/$N.png"
  done
  mkdir -p "$D/applications"
  sed "s|^Exec=$N|Exec=\"$R/build/$N\"|" "$R/dati/$N.desktop" > "$D/applications/$N.desktop"
fi
touch "$D/icons/hicolor"
update-desktop-database -q "$D/applications" || true
