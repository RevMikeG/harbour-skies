# Building Skies from source

Skies is a native Qt 5 / Sailfish Silica application written in QML and C++. The primary development target is the Sailfish OS 5.1.0.11 aarch64 SDK.

## Local build

Install the Sailfish OS SDK and librsvg tools (on Debian-based hosts: `sudo apt-get install librsvg2-bin`). With the aarch64 target installed:

```sh
git clone https://github.com/RevMikeG/harbour-skies.git
cd harbour-skies
bash scripts/render-icons.sh
sfdk config --push target SailfishOS-5.1.0.11-aarch64
sfdk build
find . -name '*.rpm' -type f
```

Install the resulting RPM on a supported device for testing. See the [release checklist](RELEASE-CHECKLIST.md) for validation gates. Run the Harbour validator with `sfdk check -s harbour path/to/package.rpm` and investigate any failures.

GitHub Actions also provides a manually triggered SDK build workflow. Local SDK builds are recommended during development.

## Testing

The `tests/` directory contains JavaScript fixture tests. Where Node.js is available, run:

```sh
for test in tests/*.test.js; do node "$test" || exit 1; done
```

Device tests remain essential for Silica UI, Sailfish Secrets, location permissions, notification delivery, network behavior and maps. Never put API credentials in source code, logs, issues or test fixtures.

## Release builds

With all required SDK targets installed, run `bash scripts/build-release.sh aarch64 armv7hl i486` from a clean committed checkout. The script uses separate source snapshots, runs Harbour validation and writes RPMs, logs, source commit and SHA256SUMS to `$HOME/skies-release/<version>-<release>/`. Run aarch64 alone first to test the new release. `SDK_VERSION` and `OUTPUT_DIR` may override defaults. Nothing is uploaded automatically.

Before making the repo public, install Gitleaks and run `bash scripts/audit-release.sh`; manually review the release checklist. The build script does not itself establish provider permission or store approval.

For development 1.4.1-3 and later, the release wrapper invokes `bash scripts/lint-qml.sh` and saves `qml-lint.log`. On Debian the Qt 5 tool is normally provided by `qtdeclarative5-dev-tools`. Use `REQUIRE_QML_LINT=1 bash scripts/build-release.sh aarch64` to require lint rather than permit an explicitly reported skip. Qt 5 syntax lint is not a substitute for testing Silica on the phone.
