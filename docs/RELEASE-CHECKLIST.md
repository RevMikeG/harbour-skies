# Skies release gates

- [x] 0.6.0-3 device tests and Harbour validation (maintainer reported).
- [x] 0.7.0-1 all 16 device tests and Harbour validation (maintainer reported).
- [x] Initial provider terms review, [data sources](DATA-SOURCES.md) and [privacy notice](PRIVACY.md).
- [x] Initial German catalogue and isolated multi-architecture build script prepared.
- [ ] Compile 0.8.0; run existing JS fixtures and full Harbour validation on all intended architectures.
- [ ] Test German system locale, English fallback, warning text, graph labels and text layout; complete remaining translations before claiming full German support.
- [ ] Confirm Met Office bring-your-own-key arrangement and RainViewer public distribution permission, or revise/disable affected features before publishing.
- [ ] Confirm current provider-specific credit, usage limits, cache behavior and terms.
- [ ] Upload the three original screenshots to docs/screenshots; verify no sensitive locations or keys and current UI representation.
- [ ] Run scripts/audit-release.sh locally; review complete history, branches/tags, artifacts, screenshots and issue content; rotate any exposed credentials.
- [ ] Review privacy notice, provider terms and packaging permissions (Internet, Location, Secrets).
- [ ] Review final GitHub release notes, store description, architecture compatibility and checksums.
- [ ] Only after gates: make repository public and publish beta; submit to Harbour when stable. Passing the validator is not store approval.
