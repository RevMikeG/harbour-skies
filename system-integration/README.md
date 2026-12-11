# Skies System Integration — prototype 0.1.0

This independent native Sailfish Weather backend requests the UK Met Office model via Open-Meteo, like the key-free source in Skies. It uses the system weather framework's existing location configuration and requests, not Skies' private settings or cache. It does not read, store or transfer Met Office API keys.

Based on the upstream Sailfish Weather OpenMeteo backend, BSD-3-Clause; copyright and license are retained in the QML source. Uses the installed framework's BackendUtils, GeoNames and WeatherTypeDescriptions helpers. Requires Sailfish OS with dynamic backend discovery, tested installation target 5.2.0.22 (device testing pending).

For a temporary developer test, install only SkiesBackend.qml into /usr/share/sailfish-weather/backends/ with permissions 0644, without replacing any existing file. Reboot so the native framework discovers it. Select Skies (Open-Meteo) in native Weather settings; add a location if needed because locations are provider-specific. Native Weather and Lock Screen support must be checked on device.

To remove, select MET Norway first, then delete only the installed SkiesBackend.qml and reboot. No system QML files are patched. A standalone companion RPM is planned after verification.

The stock banner's launch action calls org.sailfishos.weather.activateWindow, so this prototype does not change which application opens. Authenticated Met Office integration requires a separate secure design. Review provider terms for system background refresh and distribution before public release.
