#!/bin/bash
# Dal motore installato in dest/ alla cartella bundle/ che va accanto all'app.
set -e
D=$(cd "$(dirname "$0")" && pwd); S=; ST=strip; [ "${ARCH:-x86_64}" = x86_64 ] || { S=-$ARCH; ST=true; }
O=$D/bundle$S.nuovo; I=$D/dest$S/usr
rm -rf "$O"; mkdir -p "$O"/{lib,libexec,qml}
cp -a "$I"/lib64/libQt6WebEngine{Core,Quick,QuickDelegatesQml}.so.* "$O/lib/"
cp "$I/lib64/qt6/libexec/QtWebEngineProcess" "$O/libexec/"
cp -r "$I/share/qt6/resources" "$O/resources"
cp -r "$I/share/qt6/translations/qtwebengine_locales" "$O/locales"
cp -r "$I/lib64/qt6/qml/QtWebEngine" "$O/qml/"
find "$O" -type f \( -name '*.so*' -o -name QtWebEngineProcess \) -exec $ST --strip-unneeded {} +
rp(){ patchelf --set-rpath "$1" "$2"; }
for f in "$O"/lib/*.so.*; do [ -L "$f" ] || rp '$ORIGIN' "$f"; done
rp '$ORIGIN/../lib' "$O/libexec/QtWebEngineProcess"
find "$O/qml" -name '*.so' | while read -r f; do rp "\$ORIGIN/$(realpath --relative-to="$(dirname "$f")" "$O/lib")" "$f"; done
find "$O" -type f \( -name "*.so*" -o -name QtWebEngineProcess \) -exec python3 "$D/rimuovi-percorsi.py" "$D" {} +
rm -rf "$D/bundle$S"; mv "$O" "$D/bundle$S"; du -sh "$D/bundle$S"
