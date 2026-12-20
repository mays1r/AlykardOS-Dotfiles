#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
bash -n installer/isolated.sh
t=$(mktemp -d)
trap 'rm -rf "$t"' EXIT
mkdir -p "$t/.config/angelos" "$t/.config/niri" "$t/.local/state/angelos"
echo keep > "$t/.config/angelos/settings.json"
echo '// keep' > "$t/.config/niri/config.kdl"
echo 'Installing configuration' > "$t/.local/state/angelos/install-test.log"
check_home() { (cd "$t"; find . -type f -exec sha256sum {} + | sort); }
before=$(check_home)
for f in install.sh .install; do
  if HOME="$t" bash "$f"; then exit 1; fi
done
XDG_STATE_HOME="$t/.local/state" HOME="$t" bash install.sh --audit | grep -F 'Installing configuration'
[[ $(check_home) == "$before" ]]
echo 'Original profile unchanged'

# Exercise session registration in a temporary filesystem with no privileged writes.
sed -n '/^install_session() {/,/^}/p' installer/isolated.sh |
  sed '/^  local launcher=/s|/usr/local/bin/alykard-niri-session|'"$t"'/launcher|g; s|/usr/share/wayland-sessions/niri-alykardos.desktop|'"$t"'/entry|g; s| -x /usr/bin/niri | -x /bin/sh |' > "$t/session.sh"
source "$t/session.sh"
dest=/home/alykard
as_profile() { return 0; }
stop() { echo "$*" >&2; exit 1; }
sudo() { /usr/bin/install -D -m "$4" /dev/stdin "${10}"; }
sed -n '/^#!\/bin\/sh$/,/^exec .*"\$@"$/p' installer/isolated.sh | head -3 > "$t/launcher"
sed -n '/^\[Desktop Entry\]$/,/^DesktopNames=niri$/p' installer/isolated.sh | head -6 > "$t/entry"
install_session
install_session
sh -n "$t/launcher"
grep -Fx "Exec=/usr/local/bin/alykard-niri-session" "$t/entry"
grep -Fx 'Name=Niri (AlykardOS)' "$t/entry"
if [[ $(id -un) != alykard ]] && "$t/launcher"; then exit 1; fi
echo custom > "$t/entry"
if (install_session); then exit 1; fi
grep -Fx custom "$t/entry"
