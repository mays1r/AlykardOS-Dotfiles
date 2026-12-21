#!/usr/bin/env bash
set -euo pipefail
export XDG_RUNTIME_DIR
XDG_RUNTIME_DIR=$(mktemp -d)
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1
export QT_QPA_PLATFORM=wayland QT_QUICK_BACKEND=software ALUCARD_CHECK=1 ALUCARD_ROOT="$PWD"
echo 'output * mode 1280x768' > "$HOME/sway.conf"
sway -c "$HOME/sway.conf" >"$HOME/compositor.log" 2>&1 &
pid=$!
trap 'kill "$pid" 2>/dev/null || true' EXIT
for attempt in {1..60}; do
    for sock in "$XDG_RUNTIME_DIR"/wayland-*; do
        if [[ -S $sock ]]; then export WAYLAND_DISPLAY="${sock##*/}"; break 2; fi
    done
    sleep 0.1
done
[[ -n ${WAYLAND_DISPLAY:-} ]] || { cat "$HOME/compositor.log"; exit 1; }
timeout 20 qs -p "$PWD/.config/quickshell/alucard/shell.qml" > "$HOME/output" 2>&1 || { cat "$HOME/output"; exit 1; }
cat "$HOME/output"
grep -q 'Alucard UI OK' "$HOME/output"
if grep -E 'TypeError|ReferenceError|Binding loop|Unable to assign|Cannot assign|Cannot read property' "$HOME/output"; then exit 1; fi
