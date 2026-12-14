# Technical audit — 1.4.1 development 3

## Confirmed from source

- QtQuick 2.6, Silica 1.0, QtQuick.LocalStorage 2.0, QtPositioning 5.2, Nemo.Notifications 1.0 are used by the application. The RPM explicitly declares Silica, LocalStorage, Positioning, notifications and Secrets daemon/plugins. Compiled Qt, Sailfish application and Secrets libraries are linked; RPM dependency generation and clean-device install still need verification. Keep existing dependencies and Internet, Location, Secrets permissions; no new permissions requested.
- `image://theme/icon-cover-refresh` is present in the application cover and in moWerk's `SailfishOS/system_icons.json`. The catalogue identifies its source as Jolla's icon reference, extracted 2026-10-26; this is catalogue evidence, not a fresh device icon inventory. Custom weather symbols are not theme icon names. A full automated icon scan is added to the tests.
- The forecast transition changes to OpacityAnimator. Map playback timers schedule data frames, rather than animating item geometry. Keep DWD shader/buffering intact. Device review of the opacity transition remains necessary.
- Forecast graph rain colour uses Theme.highlightColor. UV categories, warning severity, meteorological symbols and map palettes retain semantic colours. Canvas coordinates and one-pixel graph lines are drawing geometry, not physical touch targets. Full ambience/contrast and spacing review remains a device task.
- Warning count and notification overflow use Qt numerus messages with complete English singular/plural source phrases, avoiding English '(s)' fallback. German forms supplied. Full qsTrId migration is deferred: existing source-context catalogues and JS fallback must not regress. This is partial conformity, not full translation migration.
- Build wrapper runs Qt 5 QML syntax lint when installed and records its output. Missing tool is explicitly unverified; REQUIRE_QML_LINT=1 makes it mandatory. No runtime Silica or dependency verification is inferred from lint.

## Still to verify

Run all fixtures, QML lint, SDK builds and Harbour validator; inspect generated RPM Requires on each architecture, and test on a clean supported device if available. Test English/German singular and plural warning messages, ambience contrast, location swipes, cover refresh, map playback, existing API keys and notifications. Actual locked Secrets failure recovery is still unverified.

## Subsequent device evidence

On 2026-12-14 the maintainer reported all 16 development 3 device checks passed, including the transition, ambience, warning count display in both languages, refresh icon, credential retention and map playback. These results supersede the corresponding pending device checks above; they do not establish independent review, complete contrast coverage, clean-device dependencies or failure injection. Final build/lint logs remain to be recorded.
