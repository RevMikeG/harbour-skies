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

## 0.9.1 regression gate

- [x] 0.9.0-1: all 17 reported validation checks and seven automated suites passed; all three architectures built; automated credential scans passed.
- [x] Maintainer reports submission to Harpoon and Jolla Store.
- [ ] Verify 0.9.1 icons remain visible after repeated minimise/restore, switching apps, cover transitions and lock/unlock, including offline use.
- [ ] Check daily/hourly symbols, graphs, compass, active cover and map warning outlines; no location switch or extra network refresh should be needed for repaint.
- [ ] Compare new icon in app grid with native Sailfish icons. Rerun Harbour validator and build matching RPMs before replacing store submissions.

- [ ] Publish v0.9.1 as a normal GitHub release titled Skies 0.9.1 after validating the final RPMs. Use plain 0.9.1 in store listings.
