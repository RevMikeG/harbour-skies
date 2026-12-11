#!/bin/sh
# SPDX-License-Identifier: MIT
set -eu
fail() { printf 'Error: %s\n' "$*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || fail "Run with devel-su sh uninstall.sh"
[ "$#" -eq 0 ] || fail "Usage: devel-su sh uninstall.sh"
dir=/usr/share/sailfish-weather/backends
dest="$dir/SkiesBackend.qml"
state=/var/lib/skies-events-weather
[ -d "$state" ] && [ ! -L "$state" ] || fail "No managed installation backup found; nothing removed"
[ -f "$state/installed.sha256" ] || fail "Incomplete backup state; nothing removed"
[ -f "$dest" ] && [ ! -L "$dest" ] || fail "Backend missing or not a regular file; nothing removed"
if rpm -qf "$dest" >/dev/null 2>&1; then
    fail "Backend now belongs to an RPM; nothing removed"
fi
actual=$(sha256sum "$dest" | awk '{print $1}')
[ "$actual" = "$(cat "$state/installed.sha256")" ] || fail "Backend changed since install; nothing removed"
if [ -f "$state/original.qml" ] && [ ! -e "$state/original.absent" ]; then
    tmp=$(mktemp "$dir/.skies-restore.XXXXXX")
    trap 'rm -f "$tmp"' EXIT
    trap 'exit 1' HUP INT TERM
    cp -p "$state/original.qml" "$tmp"
    mv -f "$tmp" "$dest"
    echo "Restored the previous Skies backend."
elif [ -f "$state/original.absent" ] && [ ! -e "$state/original.qml" ]; then
    rm "$dest"
    echo "Removed the Skies backend."
else
    fail "Invalid backup state; nothing removed"
fi
rm -f "$state/installed.sha256" "$state/original.qml" "$state/original.absent"
rmdir "$state"
echo "Reboot to reload the native weather provider list."
