#!/bin/bash
# Sorgenti puliti di QtWebEngine 6.140.1 (278f27ce + 3rdparty 06cf2ce691) + patches/
set -e
cd "$(dirname "$0")"
# clone git di qtwebengine 6.140.1 (col sottomodulo src/3rdparty)
Q=${QTWEBENGINE_GIT:-$HOME/Developing/SailfishOS/RooTitanium/scratch/qtwebengine-6.140.1}
mkdir -p qtwebengine
git -C "$Q" archive HEAD | tar -x -C qtwebengine
mkdir -p qtwebengine/src/3rdparty
git -C "$Q/src/3rdparty" archive HEAD | tar -x -C qtwebengine/src/3rdparty
cd qtwebengine
for p in ../patches/0*.patch; do echo "== $(basename $p)"; patch -p1 --fuzz=0 --no-backup-if-mismatch < $p | grep -vE '^patching file' || true; [ ${PIPESTATUS[0]} = 0 ]; done
find . -name '*.rej' | head
echo "ESTRATTO $(find . -type f | wc -l) file"
