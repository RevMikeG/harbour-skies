# Skies release gates

- [x] 0.6.0-3 device tests and Harbour validation (maintainer reported).
- [x] 0.7.0-1 all 16 device tests and Harbour validation (maintainer reported).
- [x] 0.8.0-1 all 11 device tests and Harbour validation, including initial German localisation (maintainer reported).
- [x] Initial provider terms review, data sources and privacy notice.
- [x] Three screenshot PNGs present under corrected filenames and referenced in README and beta release notes.
- [x] Beta 1 expanded German catalogue and release notes prepared.
- [ ] Run JavaScript fixtures; compile 0.9.0-1 and test English and German on aarch64, including translated weather descriptions, graphs, notification text and existing keys.
- [ ] Validate intended armv7hl and i486 RPMs separately; only advertise tested compatibility.
- [x] Provider permissions confirmed by the maintainer on 11 December 2026.
- [ ] Confirm current provider-specific credits, usage limits and cache behaviour.
- [ ] Visually review screenshots for private information and attribution; verify rendered release images after publication.
- [ ] Run scripts/audit-release.sh locally; review complete history, branches/tags, artifacts, issue content and screenshots; rotate any exposed credentials.
- [ ] Review privacy notice and packaging permissions (Internet, Location, Secrets).
- [ ] Review checksums, final release notes and store descriptions.
- [ ] Only after gates: make repository public and publish beta; submit to Harbour when stable. Passing validator is not store approval.

## 0.9.1 regression gate

- [x] 0.9.0-1: all 17 reported validation checks and seven automated suites passed; all three architectures built; automated credential scans passed.
- [x] Maintainer reports submission to Harpoon and Jolla Store.
- [ ] Verify 0.9.1 icons remain visible after repeated minimise/restore, switching apps, cover transitions and lock/unlock, including offline use.
- [ ] Check daily/hourly symbols, graphs, compass, active cover and map warning outlines; no location switch or extra network refresh should be needed for repaint.
- [ ] Compare new icon in app grid with native Sailfish icons. Rerun Harbour validator and build matching RPMs before replacing store submissions.

- [ ] Publish v0.9.1 as a normal GitHub release titled Skies 0.9.1 after validating the final RPMs. Use plain 0.9.1 in store listings.

## 1.3.0 precipitation regression gate (unreleased)

- [ ] Run every existing JS fixture plus dwd-forecast.test.js; build and validate all intended architectures before release.
- [ ] Upgrade from 1.2.0: retain saved places, per-location automatic/manual model choice and isolated caches; Met Office direct forecasts unaffected. Verify GPS, offline data, units, wind/UV, graphs and cover.
- [ ] Verify both secure key slots survive upgrade, unchanged and replaced keys can be saved, notifications open the warning, duplicate alerts suppressed, warning banner can be hidden independently; main pulley still at most five items, About in Settings.
- [ ] Check observed radar opt-in/coverage/attribution, map pan/pinch/rotation, warning polygons and marker alignment; minimise/restore/lock and offline cases.
- [ ] DWD opt-in defaults off; no calls when disabled. Test forecast-only, radar-only, combined timeline, Latest, play/pause, scrub, panning, zoom, landscape, outside/partial domain, model-run changes and stale/failed/empty responses. Verify exact Web Mercator alignment and PNG palette against legend, GPU shader fallback and performance. Confirm one-hour accumulation labels, no false radar/forecast equivalence.
- [ ] Check DWD and RainViewer independent request budgets, cache behaviour, user agent and credits; no credential transmission to map providers. Review German translations and privacy. No changes to optional native Events integration.
- [ ] Release only after on-device regression checks and Harbour validation; main remains stable until explicit approval.

### 1.3.0 Beta 1 device results — 11 December 2026

Maintainer-reported on-device test results for 1.3.0-1 (development candidate). All 13 listed checks passed:

- [x] Existing saved locations and settings retained.
- [x] Existing Met Office keys retained.
- [x] Ordinary weather forecasts working.
- [x] Historical radar still working.
- [x] Predicted precipitation displays.
- [x] Timeline moves between observed and predicted frames.
- [x] Forecast colours and legend match.
- [x] Map alignment correct when panning and zooming.
- [x] UK warning polygons still display.
- [x] Playback works correctly.
- [x] Minimise and restore without losing imagery.
- [x] Offline and unavailable-data handling.
- [x] German localisation.

The broader release gates above remain open until the remaining specific scenarios, automated tests, provider review and architecture-specific build/Harbour results are confirmed. No public release or merge is implied by this record.

### Architecture validation — 11 December 2026

Maintainer reports all three 1.3.0-1 architecture builds passed Harbour validation:

- [x] aarch64
- [x] armv7hl
- [x] i486

This does not imply physical-device testing on all architectures or a completed provider review. The scheduled publication still requires an approved draft with matching build commit and checksums.

## 1.3.1 map buffer development gate

- [ ] Run all JavaScript fixtures and build/validate the aarch64 candidate, then remaining architectures before release.
- [ ] On a slow connection, previous DWD frame remains visible during loading, with its actual forecast time and model run in the header; slider selects the requested frame. Replacement becomes visible only when ready.
- [ ] Rapid scrubbing, playback, failed/timeout requests, Latest retry, and returning to the currently displayed frame. Late replies never replace the selected frame.
- [ ] Pan, zoom, rotation, outside coverage, disable forecast and switch to observed radar: never retain a geographically or temporally mislabelled forecast. Warning boundaries, markers, map colours, legend, resume and offline remain correct.
- [ ] Existing saved places, credentials, forecasts, warnings, settings and German localisation retained. No changes to the scheduled 1.3.0 release or native Events add-on.

## 1.4.0 UI preview 1

- [ ] Swipe left/right on the location heading, indicators and current conditions; wrap at first/last location; one location disables switching.
- [ ] Tap heading/indicators to open Locations, including with one saved location. Pulley retains five entries.
- [ ] Vertical scrolling and pull-down menu remain responsive; hourly forecast scrolls independently and resets on location change; chart taps, day details, warnings and map buttons remain functional. Test native edge gestures and landscape.
- [ ] Rapid location switching, offline cache, saved locations, model overrides, secure keys, warnings, map playback and localisation retain previous behaviour.
- [ ] Build and Harbour validation; no merge or release until device checks pass.

### Device test results — 12 December 2026

Maintainer reports all 13 checks passed on the Jolla for 1.4.0-1:

- [x] Swipe left to next location.
- [x] Swipe right to previous location.
- [x] Wrap between first and last locations.
- [x] Location indicators update correctly.
- [x] Tap location name to open saved locations.
- [x] Smooth transition between locations.
- [x] Vertical scrolling remains responsive.
- [x] Hourly forecast scrolls independently.
- [x] Graphs and daily forecast remain interactive.
- [x] Pulley menu works normally.
- [x] Portrait and landscape layouts.
- [x] DWD animation still works without freezing.
- [x] Existing settings and API keys retained.

Remaining broader scenarios and architecture-specific Harbour validation are not implied by these results. Keep the tested navigation as the baseline for subsequent UI work.

## 1.4.0 UI preview 2

- [ ] Current conditions fit in portrait and landscape, including long place names and descriptions, negative and Fahrenheit temperatures.
- [ ] Hourly temperature, chance, amount and wind remain readable, independently scrollable and correctly labelled.
- [ ] Daily low/high labels and range bars share one weekly scale; missing/inverted data has no bar, equal temperatures remain visible, negative and Fahrenheit values display correctly; tap days for details.
- [ ] Metric grid and UV scale readable, including missing values and approximate Met Office sunrise/sunset. English/German.
- [ ] Repeat all 13 preview 1 navigation and regression checks, including DWD playback, settings, provider/model selection and API keys; verify cached/error states, warnings and weather map access.

### 1.4.0 stable candidate — 12 December 2026

Maintainer approved the preview 2 layout for scheduled release on Friday 18 December 2026 at 09:25 GMT. The stable candidate removes the preview label and increments the RPM release to 3. Full regression results and all three architecture builds/Harbour validation remain required before uploading the approved draft. No forecast or UI behaviour changes in this packaging step.

### 1.4.0-4 map navigation candidate

- [ ] Drag the map left/right/up/down without navigating back; test fast drags and portrait/landscape.
- [ ] Back button returns to the forecast, including during playback; reopen the map and verify Layers, Centre, zoom, timeline, DWD buffering and RainViewer.
- [ ] Back navigation remains normal in other pages; system edge gestures remain under Sailfish control.
- [ ] German button labels fit; run JavaScript checks, device regression and Harbour validation before changing the scheduled draft.

## 1.4.1 conformity series — final gate

Prior device results (maintainer-reported):
- [x] 1.4.1-1 interface changes working.
- [x] 1.4.1-2: all 13 normal-operation checks passed, including both credentials, settings, notification delivery, foreground/background use, cache and maps.
- [x] 1.4.1-3: all 16 device checks passed, including ambience, animation, English/German counts, cover, keys, forecasts, map playback and both orientations.

Before publication of the final package:
- [ ] Run all Node fixtures and record results; require Qt 5 lint with REQUIRE_QML_LINT=1. Retain logs.
- [ ] Build aarch64, armv7hl and i486 from the exact committed source; retain each Harbour log and RPM dependency listing.
- [ ] Install the final aarch64 package, confirm installed version and repeat representative regression checks; inspect runtime logs for new warnings.
- [ ] Test controlled failed-unlock recovery without deleting real credentials, preferably on a dedicated test device. If deferred, disclose the limitation.
- [ ] Verify dependency resolution on a clean supported device when available; do not imply that all architectures have been physically tested.
- [ ] Review current privacy and provider requirements, release notes and version-specific screenshots.
- [ ] Review the code and unresolved findings; record any independent review separately.
- [ ] Verify SHA256SUMS and source-commit.txt against the three intended RPMs and reviewed source. Review generated release metadata and retain source provenance.
- [ ] Obtain explicit release approval. Do not alter existing scheduled 1.3.1 or 1.4.0 drafts.

### Final maintainer report — 14 December 2026

- [x] Qt 5 syntax lint passed (reported log).
- [x] Final 1.4.1-4 builds and Harbour validation for aarch64, armv7hl and i486 (maintainer reported).
- [x] Final build working on Jolla (maintainer reported).
- [x] Explicit approval to publish 1.4.1 now, superseding unpublished 1.3.1 and 1.4.0.
- [ ] Verify local and uploaded asset checksums and exact source commit before publication.

Remaining limitations: actual failed-unlock recovery, clean-device dependency testing and independent review. Publication approved with these limitations. Earlier instructions to preserve the two pending schedules are superseded by this explicit approval.

## 1.4.2-1 reboot recovery gate

- [x] Expanded Secrets policy and simulated startup functions for both providers pass; old policy fails the new regression fixture.
- [ ] Upgrade without re-entering the forecast and warning keys; reboot, unlock the phone and launch Skies. Verify fresh forecasts and warnings appear without pressing Retry unlock.
- [ ] Verify ordinary relaunch, immediate settings navigation, minimise/restore during recovery, and manual retry if automatic attempts fail. If the OS requires authentication, ensure there are no recurring automatic prompts. Check cached forecasts and secure references remain intact.
- [ ] Confirm Open-Meteo works without a key, separate warning key still works, and settings, maps and notifications remain unchanged.
- [ ] Run full JavaScript suite, Qt 5 lint, SDK builds and Harbour validation. Do not merge or publish until device test and release gates pass.
