# Development state

2026-12-14 — 1.4.1 stage 1. Base: `e6f6ecfb1b206a0d26e65bc240de0a80faeefc0c`. Main and scheduled releases untouched. Mike Green reported all eleven map tests and three architecture Harbour validations for 1.4.0-4. Stage 1: native UI refinements; source checks only, device and build pending. Later stages: Secrets recovery, build and translation audit, reviewer documentation.

Mike reported forecast-models.test.js failed (4 == 5) after the intentional pulley reduction. Corrected the two old five-item assertions; rerun full suite before building. No runtime changes.

Mike reported 1.4.1-1 device testing successful. Development 2 introduces bounded silent retries for saved Secrets reads, foreground recovery, an explicit interactive retry, and protection against blank settings overwriting a locked key. Runtime and authentication failure injection not yet checked.

Mike reported all 13 normal-operation device regression checks passed for 1.4.1-2; actual failed authentication recovery remains unverified. Development 3 adds lint integration, plural strings, forecast graph ambience and opacity animation refinement. See TECHNICAL-AUDIT.md. Build and device checks pending.

2026-12-14 — Development 3: maintainer reported all 16 device checks passed, including swipe transition, ambience changes, weather/UV colours, English/German warning counts, cover refresh, both keys and forecast providers, map navigation, DWD, RainViewer and orientations. Development 4 adds maintainer and reviewer documentation plus version identification; runtime code otherwise unchanged. Final lint/test/build logs, all three architecture validations, controlled authentication-failure recovery, clean-device dependencies and independent review remain open. Main and scheduled releases are not changed.

2026-12-14 — Maintainer reports final 1.4.1-4 three-architecture builds and validation complete and working on his Jolla. QML lint passed in the supplied log. The spec header newline was corrected in tested commit `5ca28570d349371def086a8832cdd73611e2e17c`. Maintainer approved immediate publication of 1.4.1 instead of the pending 1.3.1 and 1.4.0 releases. Scheduled workflow definitions removed; release upload and publication remain separate. Actual failed authentication recovery, clean-device dependencies and independent review remain unverified.
