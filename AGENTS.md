# Skies development conventions

## Project and supported environment
- Maintainer: Mike Green (RevMikeG).
- Native Sailfish weather forecasts, official UK warnings and weather maps.
- Build baseline: Sailfish OS SDK 5.1.0.11, QtQuick 2.6, Silica 1.0.
- Package architectures: aarch64, armv7hl and i486. Physical-device testing has focused on aarch64; record the exact installed OS and RPM for each new test.
- Distribution: Jolla Store, Harpoon and GitHub releases.
- Device testing is performed by the maintainer. Never assume permission to change a daily phone, system services or settings.
- Use a clean checkout, the documented SDK build wrapper, Qt 5 lint and Node fixtures. Do not commit private machine names, paths, device identifiers or credentials.

## Native interface
- Follow [Jolla design guidance](https://sailfishos.org/design/) and the [Sailfish developer documentation](https://docs.sailfishos.org/). Consult [moWerk's Sailfish design reference](https://github.com/moWerk/sailfish-rag/blob/main/SailfishOS/design_guide.json) for platform conventions.
- Use Silica pages, dialogs, lists, context menus, scroll decorators, placeholders and native cover actions. Use no more than four pulley actions and two cover actions.
- Use Theme fonts, ambience colours, margins and adequately sized touch areas. Check icons against the platform catalogue and on a device. Test portrait and landscape.
- Keep the selected-location heading and indicator navigation discoverable with one or multiple locations.
- Preserve the weather map's explicit Back button and disabled swipe-back: ordinary backward navigation interfered with panning in device tests.
- Keep meaningful meteorological, warning, UV and map colours. Do not replace semantic colours with ambience colours indiscriminately.
- Agree changes to the visible design before implementation, and verify the rendered result on the phone.

## Data, security and compatibility
- Preserve saved locations, provider choices, units, offline caches, model overrides and credential migration.
- Keep forecast and warning credentials separate. Never delete or replace a stored credential merely because its unlock failed. Preserve the existing secure reference until replacement succeeds.
- Bound automatic retries, avoid repeated authentication prompts and defer retries during settings edits.
- Preserve warning freshness and provenance, map attribution and provider-specific request limits. Observed radar is not forecast precipitation.
- Keep DWD frame buffering unchanged unless a specific defect warrants a separately tested fix.
- Keep the optional Events integration separate from the Harbour RPM.
- Use complete translation phrases, numerus forms and readable English fallback. Do not migrate the translation catalogue without verifying all supported languages.
- No new dependencies, permissions, kernel or system modifications without an agreed need and verification of compatibility.

## Testing and maintenance
- Establish a reproducible test before changing a defect. Separate source inspection, inferred causes, actual logs and maintainer-reported results.
- Use small changes with clearly stated acceptance criteria. After two unsuccessful fixes, revisit the diagnosis before trying another.
- Cover missing, malformed, boundary and concurrent cases. Where feasible, demonstrate that a new regression test detects a deliberately reintroduced bug in an isolated test copy.
- Run fixtures, Qt 5 syntax lint, SDK build and Harbour validation. Verify installed package version; collect redacted runtime logs with QT_LOGGING_TO_CONSOLE=1 where appropriate.
- Test real device behaviour; build success does not prove UI correctness or authentication recovery. Test dependencies on a clean supported device when one is available.
- Record what was checked and what was not in docs/STATE.md, docs/FINDINGS.md and docs/RELEASE-CHECKLIST.md.
- Use focused commits with short imperative subjects, rationale, verification and limitations. Fix forward; do not rewrite published history.
- Keep main and scheduled release drafts protected. Use a development branch until the maintainer has approved the tested candidate. Verify exact source commit, architecture files and checksums before publication.

See [reviewer guide](docs/review-and-architecture-hints.md), [build instructions](docs/BUILDING.md) and [release gates](docs/RELEASE-CHECKLIST.md).
