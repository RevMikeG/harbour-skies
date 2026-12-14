#!/usr/bin/env bash
# Build and validate each architecture from a separate clean snapshot of HEAD.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
if [[ -n "$(git status --porcelain --untracked-files=no)" ]]; then
    echo "Commit tracked changes before building a release." >&2; exit 1
fi
sdk_version="${SDK_VERSION:-5.1.0.11}"
version="$(awk '/^Version:/ {print $2}' rpm/harbour-skies.spec)"
release="$(awk '/^Release:/ {print $2}' rpm/harbour-skies.spec)"
out="${OUTPUT_DIR:-$HOME/skies-release/$version-$release}"
mkdir -p "$out"
out="$(realpath "$out")"
commit="$(git rev-parse HEAD)"
bash scripts/lint-qml.sh 2>&1 | tee "$out/qml-lint.log"
printf '%s\n' "$commit" > "$out/source-commit.txt"
work="$(mktemp -d "$HOME/skies-build.XXXXXX")"
trap 'rm -rf -- "$work"' EXIT
if [[ $# -eq 0 ]]; then set -- aarch64 armv7hl i486; fi
for arch in "$@"; do
    case "$arch" in aarch64|armv7hl|i486) ;; *) echo "Unsupported architecture: $arch" >&2; exit 1;; esac
    target="SailfishOS-$sdk_version-$arch"
    dir="$work/$arch"
    mkdir "$dir"
    git archive "$commit" | tar -x -C "$dir"
    (
        cd "$dir"
        bash scripts/render-icons.sh
        sfdk -c "target=$target" build 2>&1 | tee "$out/build-$arch.log"
        rpm="RPMS/harbour-skies-$version-$release.$arch.rpm"
        test -s "$rpm"
        sfdk -c "target=$target" check -s harbour "$rpm" 2>&1 | tee "$out/harbour-$arch.log"
        cp "$rpm" "$out/"
    )
done
(
    cd "$out"
    sha256sum harbour-skies-"$version-$release".*.rpm > SHA256SUMS
)
echo "Validated build outputs: $out"
echo "No files have been published. Review release gates before uploading."
