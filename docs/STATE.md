# Development state

2026-12-14 — 1.4.1 stage 1. Base: `e6f6ecfb1b206a0d26e65bc240de0a80faeefc0c`. Main and scheduled releases untouched. Mike Green reported all eleven map tests and three architecture Harbour validations for 1.4.0-4. Stage 1: native UI refinements; source checks only, device and build pending. Later stages: Secrets recovery, build and translation audit, reviewer documentation.

Mike reported forecast-models.test.js failed (4 == 5) after the intentional pulley reduction. Corrected the two old five-item assertions; rerun full suite before building. No runtime changes.
