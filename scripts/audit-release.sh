#!/usr/bin/env bash
# Local checks only; never print a detected credential.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
if ! command -v gitleaks >/dev/null; then
    echo "Install Gitleaks from its official releases, then rerun. No secret scan performed." >&2
    exit 1
fi
# Feature-detect commands rather than assuming a particular distro version.
help="$(gitleaks --help)"
if grep -Eq '^[[:space:]]+git[[:space:]]' <<< "$help" && grep -Eq '^[[:space:]]+dir[[:space:]]' <<< "$help"; then
    gitleaks git --redact --log-opts="--all" .
    gitleaks dir --redact .
else
    gitleaks detect --source . --redact --log-opts="--all"
    gitleaks detect --source . --no-git --redact
fi
echo "Automated scans passed. Manually review commits, tags, screenshots, issue attachments, CI artifacts and git remotes before publication."
for img in forecast daily-forecast weather-map; do
    if [[ ! -s "docs/screenshots/$img.png" ]]; then
        echo "Missing README screenshot: docs/screenshots/$img.png" >&2; exit 1
    fi
done
echo "Local screenshot files present. Check visual content and attribution before publication."
