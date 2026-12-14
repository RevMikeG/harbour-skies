# Findings

- 2026-12-14, confirmed in ForecastPage.qml: five pulley items with duplicate Locations action. Retain heading gesture and add single-location hint.
- Reported by Mike Green: 1.4.0-4 map gesture tests passed. Preserve explicit Back and backNavigation:false.
- Confirmed in AboutPage.qml: eight link buttons; preserve all URLs in native rows.
- Confirmed in forecast and warning providers: failed Secrets reads do not automatically retry. Address separately.
