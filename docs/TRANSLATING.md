# Translating Skies

Alpha 8 introduces an initial German catalogue with 97 translated messages across 13 QML contexts. English remains the default source language and fallback. German is selected from the system locale; the catalogue is compiled with Qt Linguist and installed inside the application data directory.

Some dynamic status messages, weather descriptions, explanations and provider-supplied warning text remain in English. This is deliberately a first localisation pass, not a complete German translation. Official provider warning text is not machine-translated.

To extend translation coverage, wrap user-facing strings with qsTr(), use %1 placeholders for dynamic text and update the catalogue with Qt's lupdate. Edit translations/harbour-skies-de.ts with Qt Linguist and review terminology and layout on-device. Do not translate identifiers, API parameters, storage keys or official data attribution requirements.
