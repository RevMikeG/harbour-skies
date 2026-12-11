Name: harbour-skies
Version: 0.9.1
Release: 3
Summary: Native weather for Sailfish OS
License: MIT and CC-BY-3.0
URL: https://github.com/RevMikeG/harbour-skies
Source0: %{name}-%{version}.tar.bz2
BuildRequires: pkgconfig(sailfishapp)
BuildRequires: qt5-qttools-linguist
BuildRequires: pkgconfig(Qt5Core)
BuildRequires: pkgconfig(Qt5Network)
BuildRequires: pkgconfig(sailfishsecrets)
BuildRequires: pkgconfig(Qt5Qml)
BuildRequires: pkgconfig(Qt5Quick)
Requires: sailfishsilica-qt5
Requires: qt5-qtdeclarative-import-localstorageplugin
Requires: qml(QtPositioning)
Requires: nemo-qml-plugin-notifications-qt5
Requires: sailfishsecretsdaemon
Requires: sailfishsecretsdaemon-secretsplugins-default

%description
Native weather forecasts for Sailfish OS using Met Office DataHub or Open-Meteo.

%prep
%setup -q

%build
%qmake5
%make_build
lrelease translations/harbour-skies-de.ts -qm harbour-skies-de.qm

%install
%qmake5_install
# Harbour permits application-owned files beneath the app's data directory.
install -D -m 0644 LICENSE %{buildroot}%{_datadir}/%{name}/LICENSE
install -D -m 0644 docs/ICON-DESIGN.md %{buildroot}%{_datadir}/%{name}/ICON-DESIGN.md
install -D -m 0644 harbour-skies-de.qm %{buildroot}%{_datadir}/%{name}/translations/harbour-skies-de.qm
install -D -m 0644 docs/PRIVACY.md %{buildroot}%{_datadir}/%{name}/PRIVACY.md
install -D -m 0644 docs/DATA-SOURCES.md %{buildroot}%{_datadir}/%{name}/DATA-SOURCES.md

%files
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
