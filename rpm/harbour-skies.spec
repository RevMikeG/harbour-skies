Name: harbour-skies
Version: 0.5.0
Release: 1
Summary: Native weather for Sailfish OS
License: MIT
URL: https://github.com/RevMikeG/harbour-skies
Source0: %{name}-%{version}.tar.bz2
BuildRequires: pkgconfig(sailfishapp)
BuildRequires: pkgconfig(Qt5Core)
BuildRequires: pkgconfig(Qt5Network)
BuildRequires: pkgconfig(Qt5Qml)
BuildRequires: pkgconfig(Qt5Quick)
Requires: sailfishsilica-qt5
Requires: qt5-qtdeclarative-import-localstorageplugin
Requires: qml(QtPositioning)
Requires: nemo-qml-plugin-notifications-qt5

%description
Native weather forecasts for Sailfish OS using Met Office DataHub or Open-Meteo.

%prep
%setup -q

%build
%qmake5
%make_build

%install
%qmake5_install

%files
%license LICENSE
%{_bindir}/%{name}
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
