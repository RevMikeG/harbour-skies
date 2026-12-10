TARGET = harbour-skies
CONFIG += sailfishapp c++11
QT += network
CONFIG += link_pkgconfig
# Declare both libraries before qmake processes link_pkgconfig.
PKGCONFIG += sailfishapp sailfishsecrets
HEADERS += src/platform.h
SOURCES += src/main.cpp
SAILFISHAPP_ICONS = 86x86 108x108 128x128 172x172
