#!/bin/bash
# Compila l'app (non il motore) contro il Qt della distribuzione.
# Header Qt: quelli di sistema se i pacchetti -devel ci sono, altrimenti
# quelli estratti in scratch/sysroot.
set -e
R=$(cd "$(dirname "$0")" && pwd)
S=$QT_SYSROOT; [ -n "$LIBQT" ] || [ -d /usr/include/qt6/QtWebEngineQuick ] || S=${QT_SYSROOT:-$R/scratch/sysroot}
I=$S/usr/include/qt6
MOC=/usr/lib64/qt6/libexec/moc; [ -x $MOC ] || MOC=${QT_SYSROOT:-$R/scratch/sysroot}$MOC
V=$(basename "$(ls -d $I/QtCore/6.*)")
IW=${INCWE:-$I}   # header di QtWebEngine (INCWE: quelli del motore nostro)
INC="-I$I"; [ -n "$LIBQT" ] || INC+=" -I$S/usr/include"
for m in Core Gui Qml Quick DBus Network Sql; do INC+=" -I$I/Qt$m"; done
INC+=" -I$IW -I$IW/QtWebEngineCore -I$IW/QtWebEngineQuick"
INC+=" -I$I/QtCore/$V -I$I/QtCore/$V/QtCore -I$I/QtGui/$V -I$I/QtGui/$V/QtGui"
B=${BUILD_DIR:-$R/build}; mkdir -p "$B"; cd "$B"
$MOC $INC "$R/app/main.cpp" -o main.moc
# motore nostro, se c'è: link visitati (header interni) e librerie accanto all'app
E=${MOTORE:-$R/motore/bundle}; RP=
if [ -f "$E/lib/libQt6WebEngineCore.so.6" ]; then
  W=$(basename "$(ls -d $IW/QtWebEngineCore/6.*)")
  INC+=" -I$IW/QtWebEngineCore/$W -I$IW/QtWebEngineCore/$W/QtWebEngineCore -I$IW/QtWebEngineCore/$W/QtWebEngineCore/private"
  INC+=" -I$IW/QtWebEngineQuick/$W -I$IW/QtWebEngineQuick/$W/QtWebEngineQuick -I$R/motore/qtwebengine/src/core"
  RP="-Wl,-rpath,\$ORIGIN/lib"
fi
L=; for m in WebEngineQuick WebEngineCore Quick Qml Network Sql DBus Gui Core; do
  L+=" $([ -n "$RP" ] && ls "$E/lib/libQt6$m.so.6" 2>/dev/null || ls ${LIBQT:-/usr/lib64}/libQt6$m.so.6)"; done
${GXX:-g++} -std=c++20 -fPIC ${S:+-ffile-prefix-map="$S"=} -ffile-prefix-map="$R"=. ${CXXFLAGS:--O2 -Wall} $INC -I. "$R/app/main.cpp" -o rootitanium-desktop $L -ldl $LDFLAGS $RP
for f in test.qml Readability.js bergamot rootitanium.png; do ln -sfn "$R/app/$f" $f; done
[ -n "$RP" ] && for f in lib libexec resources locales qml; do ln -sfn "$E/$f" $f; done
echo "ok: $B/rootitanium-desktop"
