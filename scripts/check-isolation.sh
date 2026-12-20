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
