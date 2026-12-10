# Translating Skies

Beta 1 expands the German Qt Linguist catalogue to 267 messages. English is the source and fallback language. German is selected from the system locale and loaded before the QML interface starts.

QML uses qsTr() in screen contexts. Weather.js and ForecastUI.js use a context-specific qsTranslate helper with an English fallback for plain JavaScript fixtures. Existing storage identifiers, API parameters, official source attribution and provider-supplied warning text are not translated.

To extend coverage, use qsTr() and %1 placeholders for full messages in QML, update the TS catalogue using Qt Linguist, and review the generated catalogue before committing. The JavaScript helper messages are maintained explicitly in the TS file; preserve them when regenerating catalogues. Test in both English and German. Some dynamic text, proper names and provider details may still be English; do not claim complete German coverage until reviewed on-device.

Additional language catalogues are welcome, but they need a corresponding loader/build change before they ship.
