# Skies release gates

- [x] 0.6.0-3 device tests and Harbour validation (maintainer reported).
- [x] 0.7.0-1 all 16 device tests and Harbour validation (maintainer reported).
- [x] 0.8.0-1 all 11 device tests and Harbour validation, including initial German localisation (maintainer reported).
- [x] Initial provider terms review, data sources and privacy notice.
- [x] Three screenshot PNGs present under corrected filenames and referenced in README and beta release notes.
- [x] Beta 1 expanded German catalogue and release notes prepared.
- [ ] Run JavaScript fixtures; compile 0.9.0-1 and test English and German on aarch64, including translated weather descriptions, graphs, notification text and existing keys.
- [ ] Validate intended armv7hl and i486 RPMs separately; only advertise tested compatibility.
- [ ] Confirm Met Office bring-your-own-key arrangement and RainViewer public distribution permission, or revise/disable affected features before publishing.
- [ ] Confirm current provider-specific credits, usage limits and cache behaviour.
- [ ] Visually review screenshots for private information and attribution; verify rendered release images after publication.
- [ ] Run scripts/audit-release.sh locally; review complete history, branches/tags, artifacts, issue content and screenshots; rotate any exposed credentials.
- [ ] Review privacy notice and packaging permissions (Internet, Location, Secrets).
- [ ] Review checksums, final release notes and store descriptions.
- [ ] Only after gates: make repository public and publish beta; submit to Harbour when stable. Passing validator is not store approval.
