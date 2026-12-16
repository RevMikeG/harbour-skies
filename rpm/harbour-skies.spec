Name: harbour-skies
Version: 1.4.1
Release: 5
Summary: Native weather for Sailfish OS
License: MIT and CC-BY-3.0
URL: https://github.com/RevMikeG/harbour-skies
Source0: %{name}-%{version}.tar.bz2
BuildRequires: /usr/bin/rsvg-convert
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
Skies brings detailed weather forecasts, official UK weather warnings and
interactive weather maps together in a native Sailfish OS application.
Choose Open-Meteo or Met Office DataHub, save favourite places, explore
observed rainfall radar and predicted precipitation, and view cached forecasts
when offline. English and German interfaces are included. Some optional
services require a personal API key.

%if 0%{?_chum}
Title: Skies
Type: desktop-application
Categories:
 - Utility
Custom:
  Repo: https://github.com/RevMikeG/harbour-skies
PackageIcon: https://raw.githubusercontent.com/RevMikeG/harbour-skies/main/icons/skies.svg
Screenshots:
 - https://raw.githubusercontent.com/RevMikeG/harbour-skies/main/docs/screenshots/forcast%20%282%29.png
 - https://raw.githubusercontent.com/RevMikeG/harbour-skies/main/docs/screenshots/daily-forcast%20%283%29.png
 - https://raw.githubusercontent.com/RevMikeG/harbour-skies/main/docs/screenshots/weather-map%20%282%29.png
Links:
  Homepage: https://github.com/RevMikeG/harbour-skies
  Bugtracker: https://github.com/RevMikeG/harbour-skies/issues
%endif

%prep
%setup -q

%build
bash scripts/render-icons.sh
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
