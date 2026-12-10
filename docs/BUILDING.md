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
