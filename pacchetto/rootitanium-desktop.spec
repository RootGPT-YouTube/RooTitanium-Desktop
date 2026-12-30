# RooTitanium Desktop: Qt della distribuzione, motore QtWebEngine nostro (motore/).
# Version uguale a harbour-rootitanium (SailfishOS); Release cresce da sola per le
# correzioni solo desktop: gli aggiornamenti dell'app vedono solo un numero nuovo.
%global appdir %{_libdir}/%{name}
%global debug_package %{nil}
# il motore è già compilato, ripulito e col suo rpath: rpm non lo tocchi
%global __brp_strip %{nil}
%global __brp_strip_comment_note %{nil}
%global __brp_check_rpaths %{nil}
# le librerie accanto all'app sono private: né offerte né chieste ad altri
%global __provides_exclude_from ^%{appdir}/.*$
%global __requires_exclude ^(libQt6WebEngine(Core|Quick|QuickDelegatesQml)\\.so\\.6.*|qt6qmlimport\\(QtWebEngine.*)$

Name:       rootitanium-desktop
Version:    3.8.1
Release:    1
Summary:    RooTitanium, a Qt 6 WebEngine web browser
License:    GPL-3.0-or-later AND LGPL-3.0-only AND BSD-3-Clause AND Apache-2.0 AND MPL-2.0
URL:        https://github.com/RootGPT-YouTube/RooTitanium-SailfishOS
Source0:    %{name}-%{version}.tar.gz
# motore: cartella passata con --define "motore ..."
ExclusiveArch: x86_64 aarch64
BuildRequires: gcc-c++
BuildRequires: qt6-qtbase-private-devel
BuildRequires: qt6-qtdeclarative-devel
# moduli QML: rpm non li ricava da solo
Requires:   qt6-qtdeclarative%{?_isa}
Requires:   qt6-qtwebchannel%{?_isa}
Requires:   qt6-qtpositioning%{?_isa}
Requires:   qt6-qtwayland%{?_isa}
Provides:   bundled(qt6-qtwebengine) = 6.140.1
Provides:   bundled(chromium) = 140.0.7339.264
Requires:   hicolor-icon-theme
Recommends: xdg-desktop-portal
# aggiornamenti dall'app: pkexec, controllo della firma, installazione
Requires:   polkit
Requires:   rpm
Requires:   dnf5

%description
Web browser with the phone-style interface of RooTitanium for Sailfish OS,
in a resizable window. It ships its own Qt WebEngine, patched to run browser
extensions, on top of the Qt of the distribution.

%prep
%autosetup

%build
%if 0%{?binario:1}
mkdir -p build && cp %{binario} build/%{name}
%else
CXXFLAGS="%{optflags}" LDFLAGS="%{?build_ldflags}" MOTORE=%{motore} BUILD_DIR=$PWD/build ./compila.sh
%endif

%install
install -Dm755 build/%{name} %{buildroot}%{appdir}/%{name}
install -m644 app/test.qml app/Readability.js app/rootitanium.png %{buildroot}%{appdir}/
cp -r app/bergamot %{buildroot}%{appdir}/
cp -a %{motore}/{lib,libexec,resources,locales,qml} %{buildroot}%{appdir}/
install -d %{buildroot}%{_bindir}
install -Dm755 dati/aggiornamento/%{name}-aggiorna %{buildroot}%{_libexecdir}/%{name}-aggiorna
install -Dm644 dati/aggiornamento/RPM-GPG-KEY-%{name} %{buildroot}%{_datadir}/%{name}/RPM-GPG-KEY-%{name}
install -Dm644 dati/aggiornamento/com.github.RootGPT_YouTube.rootitanium_desktop.policy %{buildroot}%{_datadir}/polkit-1/actions/com.github.RootGPT_YouTube.rootitanium_desktop.policy
ln -s ../%{_lib}/%{name}/%{name} %{buildroot}%{_bindir}/%{name}
install -Dm644 dati/%{name}.desktop %{buildroot}%{_datadir}/applications/%{name}.desktop
for f in dati/icone/*.png; do
  install -Dm644 $f %{buildroot}%{_datadir}/icons/hicolor/$(basename $f .png)/apps/%{name}.png
done

%files
%license LICENSE NOTICE.md LICENSES/Apache-2.0.txt
%{_bindir}/%{name}
%{appdir}
%{_libexecdir}/%{name}-aggiorna
%{_datadir}/%{name}
%{_datadir}/polkit-1/actions/com.github.RootGPT_YouTube.rootitanium_desktop.policy
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png

%changelog
* Wed Dec 30 2026 RootGPT <rootgpt@localhost> - 3.8.1-1
- On-screen keyboard: it now opens every time when you move between a page, the
  address bar and an extension panel (for example the search box of Proton Pass)
- Same version number as RooTitanium for Sailfish OS, whose only change (copy in
  extension panels) was already here since 3.8-3

* Wed Dec 30 2026 RootGPT <rootgpt@localhost> - 3.8-3
- Copy works in extension panels (Proton Pass) and with the copy buttons of web sites

* Wed Dec 30 2026 RootGPT <rootgpt@localhost> - 3.8-2
- Updates from the app: daily check, notification, signed package
- On-screen keyboard opens for fields inside web pages (Wayland)
- Wider extension panels, new desktop home page
- Starts without a D-Bus session bus

* Tue Dec 29 2026 RootGPT <rootgpt@localhost> - 3.8-1
- First desktop package, same version as RooTitanium for Sailfish OS
