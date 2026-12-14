# Skies development history

The entries below preserve the original development notes and test status at the time each build was prepared. Later device testing confirmed Alpha 2, 3, 4 build 2 and Alpha 5 functionality; Alpha 6 remains pending validation.

## Alpha 1 (0.1.0-1)

Native weather for Sailfish OS. Initial development alpha using Met Office UKMO Seamless model forecasts via Open-Meteo. Independent, not affiliated with the Met Office or BBC. Forecast coordinates are sent to Open-Meteo. No API key is required for non-commercial use.

## Build
GitHub Actions builds aarch64 RPMs with the Sailfish platform SDK. The initial location is Kildwick. The forecast is model-derived, not a live observation or the official processed Met Office forecast.

Launcher artwork: original simple sun/cloud motif, transparent canvas, two diagonally opposite rounded corners. Generated at 86, 108, 128 and 172 pixels. Run `bash scripts/render-icons.sh` before building locally (requires librsvg2-bin or equivalent rsvg-convert).
Device testing and Harbour validation pending. Forecast data attribution: Met Office via Open-Meteo, CC BY-SA 4.0. See in-app About.

## Alpha 2 (0.2.0-1)
Met Office DataHub Global Spot hourly + daily via user-supplied API key. Open-Meteo remains default until configured. Settings and cached forecasts in app-local SQLite (not encrypted); do not distribute database or paste keys in issues. Direct provider times shown in UTC; missing daily sunrise/sunset are unavailable. Daily range depends on provider. GPS opt-in and saved places. Hourly refresh while running (2 calls per Met Office refresh). Build locally on fediverse; GitHub Actions is manual only. All four existing launcher icon sizes retained. Device testing and licence review pending.

## Alpha 2 build 2 (0.2.0-2)
Both chart axes now show numeric values, units, forecast times and dates; temperature graphs follow the selected temperature unit. Direct Met Office sunrise/sunset calculated locally for each forecast date using standard solar-position equations, shown in UTC with date rollover when applicable. Handles polar day/night. Existing settings, cache and launcher artwork retained. All 15 Alpha 2 build 1 device tests passed according to maintainer report; build 2 device testing pending.

## Alpha 2 build 3 (0.2.0-3)
Replace rain probability graphs with hourly precipitation amounts (mm); keep probability percentages in the forecast rows. Amounts include liquid-equivalent frozen precipitation. Met Office hourly totalPrecipAmount and Open-Meteo precipitation; daily precipitation_sum from Open-Meteo only. Met Office daily page shows total across available hourly periods, not a fabricated full-day total. No additional API calls. Refresh after upgrading to populate precipitation fields in existing caches. Device validation pending.

## Alpha 2 build 4 (0.2.0-4)
Add aligned Min, Max and Precip. % headers to the daily forecast. Preserve fixed weather-icon column width in portrait and landscape. All existing provider, cache and icon behaviour retained. Device validation pending.

## Alpha 3 (0.3.0-1)
Official UK NSWWS warnings via DataHub v1.1; requires separate free subscription and local API key. Poll feed in foreground each minute, fetch issued GeoJSON only when link changes, compare point against MultiPolygon including holes, show warning detail and validity. Never treat stale/unavailable feed as clear. No background notification service yet. Based on public v1.0 schema documentation and v1.1 endpoint descriptions; authenticated v1.1 response and device validation pending. Retains Alpha 2 settings and icons.

## Alpha 4 (0.4.0-1)
Native QML weather map with OpenStreetMap base tiles, saved place markers, pan/pinch and zoom buttons, optional RainViewer observed radar (up to 2 hours, max zoom 7), timeline playback, coverage mask, reflectivity legend, and NSWWS polygon outlines. No nowcast or satellite imagery: RainViewer discontinued these on the free service in 2026. RainViewer opt-in for personal/small community testing; confirm permission before wider release. Qt Network disk cache and identifiable user agent; 85 radar requests/minute process limit. No additional Met Office calls. Met Office Map Images are model forecasts, not observed radar; possible separate future layer. Compilation and device testing pending. Sources: https://www.rainviewer.com/api/weather-maps-api.html ; https://www.rainviewer.com/api/transition-faq.html ; https://operations.osmfoundation.org/policies/tiles/ . Alpha 3 passed all 11 maintainer device tests.

## Alpha 4 build 2 (0.4.0-2)
Rename Canvas zoom property to mapZoom to avoid redeclaring inherited Item.z; guard warning data initialization and remove reliance on Slider.pressed. Device retest required.

## Alpha 5 (0.5.0-1)
Native opt-in warning notifications via Harbour-approved Nemo.Notifications 1.0. All saved places or selected place; minimum severity; grouped new/updated warnings; locally persisted deduplication until expiry. Test notification explicitly not a warning. Foreground polling 60 s; minimised best effort 300 s when enabled; no daemon, no wakeup guarantee and no alerts when closed. Retry backoff 2 min on failures / 15 min on HTTP 429. No additional Global Spot quota. Alpha 4 build 2 reported working by maintainer. New notification integration requires device validation.

## Alpha 6 (0.6.0-1)
Sailfish Secrets owner-only device-lock storage for both provider keys; legacy settings retained until successful secure store, no new plaintext key persistence. Existing SQLite history/backups may retain old keys; rotation recommended if needed. Met Office hourly and solar display uses per-place IANA zones through Qt's DST rules; daily products remain UTC periods. Search and UK postcode results retain timezone; GPS/older unknown places default UTC and can be edited in Settings. Foreground forecast polling and resume refresh, request error backoff, persistent radar layer options, updated attribution, release checklist. No closed-app daemon; public radar permission and Harbour RPM validation outstanding. Alpha 5 passed all 14 maintainer tests; Alpha 6 build/device testing pending.

## Alpha 6 build 2 (0.6.0-2)
Explicitly declare both sailfishapp and sailfishsecrets in PKGCONFIG so the generated linker flags include both libraries. Build 1 compiled but failed to link SailfishApp symbols. Rebuild and device validation pending.

## Alpha 6 build 3 (0.6.0-3)
Harbour packaging correction: install the unmodified MIT LICENSE under /usr/share/harbour-skies/LICENSE instead of the RPM default /usr/share/licenses/harbour-skies-0.6.0/. The package retains its MIT metadata and licence text. Build 2 compiled successfully and the validator found all required launcher icons. Full validator rerun pending.

## Alpha 7 (0.7.0-1)
Alpha 6 build 3 passed device testing and Harbour validation, as reported by the maintainer. Refined Canvas weather symbols (drizzle/rain intensity, showers, sleet, hail, snow, thunder, day/night variants), wind-from compass, UV scale with unavailable state, tap-to-inspect temperature/precipitation graphs, heading-only swipe navigation, cover high/low and next measurable precipitation, and optional live GPS locality lookup through BigDataCloud with explicit opt-in. UK named GPS fixes use Europe/London; other fixes default to UTC unless configured. Existing Secrets, warning and radar features retained. Radar performance refinements deferred. Compile/device validation pending. BigDataCloud fair use: https://www.bigdatacloud.com/docs/article/fair-use-policy-for-free-client-side-reverse-geocoding-api .

## Alpha 8 (0.8.0-1)
Initial German translations (97 messages), English fallback, privacy notice, data-provider terms review, draft permission requests, release checklist and isolated multi-architecture build and local secret-audit scripts. 0.7.0-1 passed all 16 maintainer tests including Harbour validation. No new weather features. Existing radar remains opt-in for private development; public provider permissions, screenshots and complete history scan pending. Alpha 8 compilation/device tests not yet performed.

## Beta 1 (0.9.0-1)
Alpha 8 passed all 11 maintainer-reported device tests, including German and English interfaces, retained keys, maps, warnings and Harbour validation. Expanded German catalogue from 97 to 267 messages, including weather descriptions, UV categories, provider errors, map controls, notification text and help. Official warning text, API identifiers, persisted place identifiers and required attribution are preserved. Updated customer-facing README and illustrated release notes. No new weather features or changed provider permissions. Beta build, device testing, other architecture validation, repository scan and provider permission checks remain pending. No release published.

## 0.9.1 (build 1)
Fix reported disappearance of weather icons after minimising and restoring Skies. Shared ResumeCanvas repaints on restored availability, visibility and application state, with one coalesced delayed repaint; applies also to active cover, graphs, wind compass and radar warning outline. No extra weather requests are required for this repaint. Redesign launcher artwork using Jolla's circle/square hybrid shape, near-edge base geometry and simple gradient metaphor. Continue generating 86/108/128/172 px PNGs. Previous 0.9.0-1 passed all seven fixture suites, all 17 maintainer validation checks and Harbour validation on aarch64, and built all three architectures. 0.9.1-1 device regression validation pending.

### 0.9.1 (build 2)
Refine launcher icon using the maintainer-supplied original Sailfish Apps SVG template and icon library. Rounded hybrid base geometry, radial gradient and translucent overlapping artwork replace the generic badge-style icon. Document template provenance and CC BY 3.0 icon licensing separately from MIT code. Preserve all resume-rendering fixes; device and Harbour regression tests pending.

### 0.9.1 (build 3)
Use the plain 0.9.1 version in the About page, release notes and store update text; prepare a normal GitHub release rather than a pre-release. Increment RPM release for the changed About page. No additional functional changes. Device regression and packaging checks remain required.


## 1.0.0 — Stable release

First stable production release of Skies.
Retains all existing forecast providers, official UK weather
warnings, optional RainViewer radar, Sailfish Secrets,
English and German localisation, and launcher artwork.
Provider permissions confirmed by the maintainer.
Final architecture builds and regression validation required.


## 1.1.0 — Forecast wind details

Show hourly wind speeds and wind-from compass directions on the overview, daily midday wind for Met Office and maximum speed with dominant direction for Open-Meteo, plus daily and hourly wind details and gusts on the day page. Respect existing speed units; unavailable wind data is shown as a dash. Existing cache, keys and provider request counts are retained. German text and regression fixtures included. Build and device validation pending.

### 1.1.0 (build 2)
Guard the active cover warning label when no warning exists. Log numeric Sailfish Secrets read/store failure codes and the affected credential slot only; never log credential values. Keep existing storage identifiers and encryption settings unchanged. Device diagnosis pending.

### 1.1.0 (build 3)
Handle Sailfish Secrets error 47 (standalone secret already exists). Read existing credentials before saving; unchanged values succeed without rewriting. Changed values are stored under a fresh owner-only encrypted identifier before atomically committing a non-secret reference and retiring the old entry. Original identifiers remain readable for upgrades. Failed saves can be retried even if the entered key has not changed. No new plaintext credential storage. SDK and device regression checks pending.

## 1.2.0 — International forecasts and UI refinements

Open-Meteo uses best_match by default for existing and new locations, with per-place overrides for UKMO, ECMWF IFS, DWD ICON, NOAA GFS, Météo-France, Canada GEM and JMA. Provider attribution follows the selected model; Automatic can blend sources. Open-Meteo caches are separated by model (old hardcoded UKMO caches are not reused); direct Met Office cache keys and Secrets storage unchanged. UK warnings banner is independently configurable and defaults to enabled only when warnings are enabled. About moves to the Settings pulley, leaving five main pulley items. German strings and regression fixtures added. SDK, device, and live international forecast validation pending.

## 1.3.0-1 development candidate (Beta 1)

Optional DWD ICON-EU hourly predicted precipitation, up to 24 hours ahead, with a shared timeline alongside existing RainViewer observations. Direct hosted Web Mercator WMS requests, conservative European coverage, independent rate limiting, on-device palette conversion and native-palette fallback. Existing warning and model settings, secure storage and Events integration are unchanged. DWD is separately opt-in. No new API key or self-hosted infrastructure. Device, palette, projection, provider compliance and Harbour validation pending; see release checklist.

## 1.3.1-1 development candidate

Double-buffer DWD forecast images: retain the last successfully loaded image at the same map extent until the newly selected image is ready. Display the actual image timestamp and model run during loading, mark failures and retain the old frame where safe. Reject obsolete requests, clear mismatched map extents and preserve existing radar, palette, request limits and warning overlays. No additional prefetch requests. Device and Harbour validation pending.

## 1.3.1-2 development candidate

Fix suspected re-entrant buffer mutation during DWD playback. Image status callbacks only queue a timer; snapshot slot references, guard transitions, retain the previous texture after a swap, and defer page status updates. Maintainer reported 1.3.1-1 unresponsive on the second forecast frame. Device confirmation pending.

## 1.3.1-3 development candidate

The 1.3.1-2 freeze persisted with both normal and basic Qt render loops. Replace per-slot shader effects with one shared shader; retain asynchronous image loading, deferred swaps, request identity and viewport guards. No system graphics changes. Root cause not established; device validation required.

## 1.4.0-1 UI preview

Remove previous/next location buttons; swipe across the heading, location indicators or current conditions to switch saved locations. Tap the heading or indicators to open the location list. Show compact selected-location dots and a brief current-conditions transition. Preserve hourly horizontal scrolling, graph taps, daily detail navigation, vertical scrolling and the five-item pulley menu. No weather-provider, DWD renderer, credentials or system integration changes.

## 1.4.0-2 UI preview

Polish the main forecast: larger current temperature, compact high/low summary, clearer hourly value grouping, daily temperature range bars on a shared weekly scale and a responsive weather detail grid. Preserve swipe areas, five-item pulley, chart interaction, provider attribution, warning banner, map access and existing forecast data. Missing temperature ranges are not fabricated. German localisation updated. Device verification pending.

## 1.4.0-3 stable candidate

Remove the UI preview label for the planned stable release on 18 December 2026. Includes the saved-location swipe navigation and forecast layout improvements from previews 1 and 2. Final device and architecture checks pending.

## 1.4.0-4 test candidate

Disable Silica backward navigation on the weather map page only, with an explicit Back button next to Centre and Layers. Existing rendering, pan/zoom and playback logic are unchanged. Device verification pending.

## 1.4.1-1 — Native interface

Reduce forecast pulley to four actions; improve location navigation touch targets and hint, About rows, empty states and keyboard actions. Maintainer reports successful device testing.

## 1.4.1-2 — Credential recovery

Bound automatic secure-key read retries, avoid repeated interactive prompts, pause retries during settings edits, provide manual unlock and preserve existing keys. Maintainer reports 13/13 normal-operation regression checks passed; controlled authentication failure remains untested.

## 1.4.1-3 — Technical quality

Add Qt 5 syntax lint, warning numerus messages, ambience-aware graph colour and render-thread opacity animation. Review icon and dependency declarations. Maintainer reports 16/16 device checks passed.

## 1.4.1-4 — Documentation and release preparation

Add development conventions, architecture review guide, consolidated testing record and release gates. Update version identification only; no functional changes from development 3. Final architecture builds and release approval pending.
