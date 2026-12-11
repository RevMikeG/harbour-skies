#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu

fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || fail "Run with devel-su sh install.sh"
[ "$#" -eq 0 ] || fail "Usage: devel-su sh install.sh"
base=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source="$base/SkiesBackend.qml"
dir=/usr/share/sailfish-weather/backends
dest="$dir/SkiesBackend.qml"
state=/var/lib/skies-events-weather
[ -f "$source" ] || fail "SkiesBackend.qml is missing beside this script"
[ -d "$dir" ] && [ ! -L "$dir" ] || fail "Compatible Sailfish Weather backend directory not found"
for helper in BackendUtils.js GeoNames.js WeatherTypeDescriptions.js; do
    [ -r "$dir/$helper" ] || fail "Missing native Weather helper: $helper"
done
grep -q 'function providerId()' "$source" || fail "Invalid backend source"
grep -q '"skies_open_meteo"' "$source" || fail "Unexpected provider identity"
[ ! -L "$dest" ] || fail "Refusing to replace a symbolic link"
if [ -e "$dest" ]; then
    [ -f "$dest" ] || fail "Existing backend is not a regular file"
    if rpm -qf "$dest" >/dev/null 2>&1; then
        fail "Existing backend belongs to an RPM; remove that package through its package manager"
    fi
fi
hash() { sha256sum "$1" | awk '{print $1}'; }
if [ -e "$state" ]; then
    [ -d "$state" ] && [ ! -L "$state" ] || fail "Unexpected backup path"
    [ -f "$state/installed.sha256" ] || fail "Incomplete installation state; inspect $state before continuing"
    [ -f "$state/original.qml" ] || [ -f "$state/original.absent" ] || fail "Original backup state missing"
    [ -f "$dest" ] && [ "$(hash "$dest")" = "$(cat "$state/installed.sha256")" ] ||
        fail "Installed backend changed or missing; inspect it before reinstalling"
    if cmp -s "$source" "$dest"; then
        echo "Skies Events integration is already installed."
        exit 0
    fi
else
    mkdir -m 0700 "$state"
    if [ -f "$dest" ]; then
        cp -p "$dest" "$state/original.qml"
    else
        touch "$state/original.absent"
    fi
fi
tmp=$(mktemp "$dir/.skies-install.XXXXXX")
trap 'rm -f "$tmp"' EXIT
trap 'exit 1' HUP INT TERM
install -m 0644 "$source" "$tmp"
mv -f "$tmp" "$dest"
hash "$dest" > "$state/installed.sha256"
echo "Installed Skies (Open-Meteo)."
echo "Reboot, then select it in Settings > Apps > Weather."
echo "Backup state: $state"
