# RooTitanium Desktop — License Notice

RooTitanium Desktop (the application code) is distributed under the GNU General
Public License v3.0 or later (GPL-3.0-or-later): see [LICENSE](LICENSE). It is
derived from RooTitanium for Sailfish OS
(https://github.com/RootGPT-YouTube/RooTitanium-SailfishOS), same author and license.

## Third-party components

**Qt 6** — not bundled: the app uses the packages of the distribution (LGPL-3.0).

**Qt WebEngine 6.140.1** and the **Chromium** inside it (140.0.7339.264, with security
fixes backported up to 158.0.8127.89 by the Chromium project and The Qt Company)
- License: LGPL-3.0-only (Qt WebEngine), BSD-3-Clause (Chromium), plus the licenses of
  Chromium's own third-party components, among them FFmpeg (LGPL-2.1-or-later)
- Distribution: bundled as separable shared objects in `lib/`, `libexec/`, `qml/` next to
  the app, so the user can replace them (LGPL §4)
- Source: https://code.qt.io/ (qtwebengine, branch `6.140.1`, commit `278f27ce`), with the
  patches in `motore/patches/` (RooTitanium) and `motore/patches-fedora/` (Fedora)
- © The Qt Company Ltd. and contributors, © The Chromium Authors

**Readability.js** (mozilla/readability 0.6.0)
- Role: article extraction for the browser's Reader Mode (injected into the page
  on demand, rendered in an internal reader page)
- License: Apache-2.0 — text in `LICENSES/Apache-2.0.txt`
- Distribution: **bundled** as `Readability.js` (unmodified)
- Source: https://github.com/mozilla/readability (tag 0.6.0)
- © 2010 Arc90 Inc, Mozilla and contributors

**bergamot-translator** (Mozilla / Project Bergamot, npm `@browsermt/bergamot-translator` 0.4.9)
- Role: on-device translation engine behind "Translate page" (WebAssembly build
  of bergamot-translator/Marian), run in a hidden internal page; page text never
  leaves the computer
- License: MPL-2.0 — text bundled in `bergamot/LICENSE-MPL-2.0.txt`
- Distribution: **bundled** in `bergamot/` (`translator-worker.js`,
  `bergamot-translator-worker.js`, `bergamot-translator-worker.wasm`, unmodified;
  the two lines that locate the wasm and glue files are rewritten in memory at
  load time by RooTitanium's own `engine.html`)
- Source: https://github.com/browsermt/bergamot-translator
- Translation models (Firefox Translations, MPL-2.0) are **not bundled**: they are
  downloaded on first use from Mozilla's public model storage
  (https://github.com/mozilla/translations)

## Widevine (not included)

RooTitanium does **not** include, distribute or download the Widevine Content
Decryption Module (`libwidevinecdm.so`), and this repository does not link to
copies of it. The engine is built with Widevine support enabled, so a user who
has obtained the module on their own can point RooTitanium to it (Settings ›
Widevine, or the `RT_WIDEVINE_PATH` environment variable); RooTitanium then
passes its path to the engine (`--widevine-path`).

This is the method documented by Qt itself: the Widevine plugin is not bundled
with Qt WebEngine, and an application can point the engine to a copy the user
already has with the `--widevine-path` option
(https://doc.qt.io/qtwebengine/qtwebengine-features.html, "HTML5 DRM"). Linux
distributions follow the same principle of not redistributing the module: for
example Debian's `widevine-installer` package (section `contrib`, arm64,
https://packages.debian.org/sid/widevine-installer) contains only an installer
script, which the user runs to download the library from Google; the package
itself does not include it.

**Additional permission (GPL-3.0 section 7).** As the copyright holder of the
RooTitanium application code, the author grants the additional permission to
run RooTitanium together with a Content Decryption Module that the user has
obtained and installed on their own device, and to load it at run time, even
though that module is not free software. This permission covers RooTitanium's
own code only; it does not cover the third-party components listed above,
whose licenses are unaffected, and it does not grant any right to the module
itself. Whoever installs the module is responsible for complying with its
license terms.

## Trademarks

"Chromium", "Google Chrome" and "Widevine" are trademarks of Google LLC. RooTitanium is an
independent project, **not affiliated with, sponsored by or endorsed by** Google
LLC; those names are used solely for identification (e.g. of the underlying engine
and of the Client-Hints user-agent the browser presents to sites). "Qt" is a
trademark of The Qt Company Ltd.
