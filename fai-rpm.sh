#!/bin/bash
# RPM per l'architettura di questo computer, in RPMS/. Senza i pacchetti -devel
# (ARCH=aarch64: pacchetto per il tablet, con l'app già compilata in build-aarch64/)
# usa gli header di scratch/sysroot (per questo --nodeps).
set -e
R=$(cd "$(dirname "$0")" && pwd); N=rootitanium-desktop
V=$(sed -n 's/^Version: *//p' "$R/pacchetto/$N.spec")
A=$(sed -n 's/.*property string appVersion: "\(.*\)".*/\1/p' "$R/app/test.qml")
[ "$V" = "$A" ] || { echo "versioni diverse: spec $V, app $A"; exit 1; }
T=$R/scratch/rpmbuild; mkdir -p "$T/SOURCES" "$R/RPMS"
tar -C "$R" --transform "s|^|$N-$V/|" -czf "$T/SOURCES/$N-$V.tar.gz" app dati compila.sh LICENSE NOTICE.md LICENSES
ARCH=${ARCH:-x86_64}; M=$R/motore/bundle; X=(); [ $ARCH = x86_64 ] || { M=$M-$ARCH; X=(--target $ARCH --define "binario $R/build-$ARCH/$N"); }
[ -f "$M/lib/libQt6WebEngineCore.so.6" ] || { echo "manca motore/bundle"; exit 1; }
QT_SYSROOT=$R/scratch/sysroot rpmbuild -bb --nodeps --define "motore $M" "${X[@]}" --define "_topdir $T" "$R/pacchetto/$N.spec" > "$T/log" 2>&1 || { tail -30 "$T/log"; exit 1; }
L=$(sed -n 's/^Release: *//p' "$R/pacchetto/$N.spec"); P=$N-$V-$L.$ARCH.rpm
cp -v "$T/RPMS/$ARCH/$P" "$R/RPMS/"
"$R/firma.sh" "$R/RPMS/$P"
