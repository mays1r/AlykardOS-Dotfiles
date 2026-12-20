#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
bash -n install.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export XDG_CONFIG_HOME="$tmp"
export XDG_STATE_HOME="$tmp/state"
mkdir "$tmp/niri"
echo original > "$tmp/niri/config.kdl"
bash install.sh --panel
cmp .config/quickshell/alykard/shell.qml "$tmp/quickshell/alykard/shell.qml"
if bash install.sh --panel 2>/dev/null; then exit 1; fi
grep -qx original "$tmp/niri/config.kdl"
cmp .config/quickshell/alykard/Bar.qml "$tmp/quickshell/alykard/Bar.qml"
echo custom > "$tmp/quickshell/alykard/Bar.qml"
bash install.sh --update
snap=("$tmp"/state/alykard/snapshot.*)
bash install.sh --restore "${snap[0]##*/}"
grep -qx custom "$tmp/quickshell/alykard/Bar.qml"
grep -qx original "$tmp/niri/config.kdl"
if bash install.sh --restore ../bad; then exit 1; fi
printf '2\n0\n' | bash install.sh
