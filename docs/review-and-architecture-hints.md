# Review and architecture hints

Skies is a native Qt 5/Sailfish Silica application with QML presentation and providers,
a small C++ platform bridge, local caching and independently optional weather layers.
Start with the development constraints in [AGENTS.md](../AGENTS.md).

## Review scope

The 1.4.1 conformity series starts from the merged 1.4.0-4 source:
`e6f6ecfb1b206a0d26e65bc240de0a80faeefc0c`.
Compare that baseline with the checked-out 1.4.1 branch:

```sh
git diff --stat e6f6ecfb1b206a0d26e65bc240de0a80faeefc0c...HEAD
git diff e6f6ecfb1b206a0d26e65bc240de0a80faeefc0c...HEAD
```

## File map

| Area | Entry point |
|---|---|
| Window, providers and active cover | qml/harbour-skies.qml |
| Forecast and location navigation | qml/pages/ForecastPage.qml, LocationsPage.qml |
| Forecast data, settings and cache | qml/providers/OpenMeteo.qml |
| Forecast parsing and model choice | qml/providers/MetOffice.js, ForecastModels.js |
| Official warning service and alerts | qml/providers/Warnings.qml, Warnings.js, WarningAlerts.js |
| Secure keys and timezone conversion | src/platform.h |
| Credential retry policy | qml/providers/SecretRetry.js |
| Map timeline and layers | qml/pages/RadarPage.qml, RadarLayersPage.qml |
| DWD image requests and shared buffering | qml/components/DwdForecast.js, DwdFrameBuffer.qml, DwdFrame.qml |
| Rendering helpers | qml/components/WeatherIcon.qml, ForecastGraph.qml, ForecastUI.js |
| Packaging and permissions | rpm/harbour-skies.spec, harbour-skies.desktop, harbour-skies.pro |
| Build and tests | scripts/build-release.sh, scripts/lint-qml.sh, tests/ |
| Separate native Events backend | extras/events-weather/ |

## Read first

1. Check credential read/retry/editing transitions and the atomic replacement reference
   in platform.h. Confirm failed authentication cannot overwrite a stored key.
2. Check the four-item forecast pulley, location touch areas and heading entry.
3. Check warning freshness and plural phrases, and preserve English/German fallback.
4. Check DWD and radar request identity, geographic validity and actual displayed time.
5. Review package permissions and generated dependencies before clean-device testing.

## Verification and limitations

The maintainer reported 1.4.1-1 working, 13/13 normal-operation checks for 1.4.1-2
and 16/16 device checks for 1.4.1-3. These are reported device results, not independent
review. Actual failed-unlock recovery, clean-device dependencies, a complete code
review and final package validation remain open. See STATE.md and RELEASE-CHECKLIST.md.
The final documentation revision changes only the About version label and RPM release
number in application source. Forecast engines, map rendering and Events remain intact.

Read [TECHNICAL-AUDIT.md](TECHNICAL-AUDIT.md), [PRIVACY.md](PRIVACY.md) and
[DATA-SOURCES.md](DATA-SOURCES.md) for the rationale and external constraints.
