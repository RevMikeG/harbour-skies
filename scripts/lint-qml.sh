#!/usr/bin/env bash
# Qt 5 syntax lint; runtime Silica imports still require device verification.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
lint=""
if command -v qmllint-qt5 >/dev/null 2>&1; then
    lint="$(command -v qmllint-qt5)"
elif [[ -x /usr/lib/qt5/bin/qmllint ]]; then
    lint=/usr/lib/qt5/bin/qmllint
fi
if [[ -z "$lint" ]]; then
    echo "QML lint NOT RUN: install the Qt 5 declarative development tools."
    if [[ "${REQUIRE_QML_LINT:-0}" == 1 ]]; then exit 1; fi
    exit 0
fi
while IFS= read -r -d '' file; do
    echo "Lint: $file"
    "$lint" "$file"
done < <(find qml extras/events-weather -type f -name '*.qml' -print0)
echo "Qt 5 QML syntax lint passed."
