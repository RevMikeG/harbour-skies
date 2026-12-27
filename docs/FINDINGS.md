# Findings

- 2026-12-14, confirmed in ForecastPage.qml: five pulley items with duplicate Locations action. Retain heading gesture and add single-location hint.
- Reported by Mike Green: 1.4.0-4 map gesture tests passed. Preserve explicit Back and backNavigation:false.
- Confirmed in AboutPage.qml: eight link buttons; preserve all URLs in native rows.
- Confirmed in forecast and warning providers: failed Secrets reads do not automatically retry. Address separately.

- 2026-12-14, reported by Mike Green, confirmed in source: forecast-models.test.js line 33 still expected five pulley entries; location-swipe.test.js had the same stale assertion. Both now expect four. Other assertions unchanged. Full suite rerun pending.

- 2026-12-14, confirmed in source: original readKey always used SystemInteraction; a retry loop could therefore cause repeated prompts. Development 2 keeps the initial interactive read, makes automatic retries noninteractive, caps consecutive automatic retries at five, and suspends retries during settings editing. Device behaviour not yet verified.

- 2026-12-14, confirmed source: warning plurals were constructed using English suffixes. Use full numerus phrases and preserve readable English fallback. German forms and actual rendering pending.
- Confirmed source: cover refresh icon is listed in moWerk's catalogue; runtime device resolution not independently checked.

- 2026-12-14, maintainer-reported: all 13 normal-operation 1.4.1-2 checks passed; this supersedes the earlier pending device regression status, not the pending authentication-failure test.
- 2026-12-14, maintainer-reported: all 16 1.4.1-3 device checks passed, including opacity transition, graph ambience, both warning languages, cover action and map playback. Actual failed-unlock recovery and clean-device testing remain distinct gates.
- 2026-12-14, source-confirmed: the 1.4.1-4 documentation revision changes only About version and RPM release in application source. No new provider, rendering, permission or storage changes.

- 2026-12-27, maintainer-reported: following reboot, pressing Retry unlock restores API keys without any authentication prompt. Source inspection found that initial interactive reads can be skipped before foreground activation; later scheduled attempts were silent only. This is a plausible cause, not confirmed by device logs. Version 1.4.2-1 schedules the first attempt after activation, and allows one interaction-mode retry per key after a silent failure. No credential storage changes.
