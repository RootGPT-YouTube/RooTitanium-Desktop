#!/bin/bash
# Eseguito DENTRO il contenitore da costruisci.sh
set -e
D=$(cd "$(dirname "$0")" && pwd); S=$D/qtwebengine; A=${ARCH:-x86_64}; B=$D/build; [ $A = x86_64 ] || B=$D/build-$A; J=${J:-9}
T="-DCMAKE_TOOLCHAIN_FILE=/usr/lib64/cmake/Qt6/qt.toolchain.cmake"; CF=-fcf-protection; DEST=$D/dest; export STRIP=strip
if [ $A = aarch64 ]; then
  T="-DCMAKE_TOOLCHAIN_FILE=/sysroot/usr/lib64/cmake/Qt6/qt.toolchain.cmake -DQT_CHAINLOAD_TOOLCHAIN_FILE=$D/incrociato/aarch64.cmake -DQT_HOST_PATH=/usr"
  CF=-mbranch-protection=standard; DEST=$D/dest-aarch64; export STRIP=aarch64-linux-gnu-strip
  export PKG_CONFIG_SYSTEM_INCLUDE_PATH=/usr/include:/sysroot/usr/include PKG_CONFIG_SYSTEM_LIBRARY_PATH=/usr/lib64:/sysroot/usr/lib64 PKG_CONFIG_SYSROOT_DIR=/sysroot PKG_CONFIG_LIBDIR=/sysroot/usr/lib64/pkgconfig:/sysroot/usr/share/pkgconfig PKG_CONFIG_HOST=$D/incrociato/pkg-config-pc
  T="$T -DFEATURE_pkg_config=ON -DQT_FEATURE_pkg_config=ON -DGn_EXECUTABLE=$D/gn-pc/gn"
fi
export NINJAFLAGS="-j$J" NINJA_PATH=/usr/bin/ninja
F="-O2 -pipe -Wp,-D_FORTIFY_SOURCE=3 -Wp,-D_GLIBCXX_ASSERTIONS -fexceptions -fstack-protector-strong $CF -ffile-prefix-map=$D=."
case $1 in
configura)
  export CFLAGS="$F" CXXFLAGS="$F" LDFLAGS="-Wl,-z,relro -Wl,-z,now -Wl,--as-needed"
  f(){ echo "-DFEATURE_$1=$2"; }
  mkdir -p "$B/install/bin"; [ $A = x86_64 ] || cp "$D/gn-pc/gn" "$B/install/bin/"
  cmake --fresh -S "$S" -B "$B" -GNinja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr \
    $T -DBUILD_SHARED_LIBS=ON \
    -DINSTALL_ARCHDATADIR=/usr/lib64/qt6 -DINSTALL_BINDIR=/usr/lib64/qt6/bin -DINSTALL_LIBDIR=/usr/lib64 \
    -DINSTALL_LIBEXECDIR=/usr/lib64/qt6/libexec -DINSTALL_DATADIR=/usr/share/qt6 -DINSTALL_INCLUDEDIR=/usr/include/qt6 \
    -DINSTALL_MKSPECSDIR=/usr/lib64/qt6/mkspecs -DINSTALL_PLUGINSDIR=/usr/lib64/qt6/plugins \
    -DINSTALL_QMLDIR=/usr/lib64/qt6/qml -DINSTALL_TRANSLATIONSDIR=/usr/share/qt6/translations \
    -DQT_GENERATE_SBOM=OFF -DQT_DISABLE_RPATH=TRUE \
    -DQT_BUILD_EXAMPLES=OFF -DQT_BUILD_TESTS=OFF -DQT_INSTALL_EXAMPLES_SOURCES=OFF \
    $(f qtpdf_build OFF) $(f qtwebengine_widgets_build OFF) $(f webenginedriver OFF) $(f webengine_rust_build OFF) \
    $(f webengine_developer_build OFF) $(f webengine_embedded_build OFF) $(f webengine_jumbo_build ON) \
    $(f webengine_extensions ON) $(f webengine_proprietary_codecs ON) $(f webengine_printing_and_pdf ON) \
    $(f webengine_spellchecker ON) $(f webengine_native_spellchecker OFF) $(f webengine_kerberos OFF) \
    $(f webengine_webrtc ON) $(f webengine_webrtc_pipewire ON) $(f webengine_ozone_x11 ON) \
    $(f webengine_vulkan ON) $(f webengine_vaapi ON) $(f webengine_system_alsa ON) \
    $(f webengine_system_pulseaudio ON) $(f webengine_system_gbm ON) $(f webengine_system_glib ON) \
    $(f webengine_system_freetype ON) $(f webengine_system_libpci ON) $(f webengine_system_libudev ON) \
    $(f webengine_system_icu OFF) $(f webengine_system_re2 OFF) $(f webengine_system_ffmpeg OFF) \
    $(f webengine_system_zlib OFF) $(f webengine_system_minizip OFF) $(f webengine_system_harfbuzz OFF) \
    $(f webengine_system_libvpx OFF) $(f webengine_system_libxml OFF) $(f webengine_system_libpng OFF) \
    $(f webengine_system_libwebp OFF) $(f webengine_system_opus OFF) $(f webengine_system_snappy OFF) \
    $(f webengine_system_libevent OFF) $(f webengine_system_lcms2 OFF) $(f webengine_system_libtiff OFF) \
    $(f webengine_system_libjpeg OFF) $(f webengine_system_libopenjpeg2 OFF)
  grep -c "ninja" "$B/build.ninja"; grep -oE 'ninja (-j[0-9]+ )?-C [^ ]*' "$B/build.ninja" | sort | uniq -c ;;
compila) cmake --build "$B" -j"$J" ;;
installa) rm -rf "$DEST"; DESTDIR=$DEST cmake --install "$B"
  find "$DEST" -type f \( -name "*.so*" -o -name QtWebEngineProcess \) -exec $STRIP --strip-unneeded {} + ;;
app) # solo app, incrociata
  INCWE=$DEST/usr/include/qt6 QT_SYSROOT=/sysroot LIBQT=/sysroot/usr/lib64 GXX=$D/incrociato/aarch64-linux-gnu-g++ MOTORE=$D/bundle-$A BUILD_DIR=$D/../build-$A \
  CXXFLAGS="$F" LDFLAGS="-pie -Wl,-z,relro -Wl,-z,now -Wl,--as-needed" "$D/../compila.sh"
  $STRIP "$D/../build-$A/rootitanium-desktop" ;;
esac
