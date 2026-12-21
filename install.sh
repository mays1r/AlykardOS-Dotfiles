#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "$0")"
root=$PWD
account=alykard
dest=/home/alykard
repo=https://github.com/mays1r/AlykardOS-Dotfiles.git
fail(){ printf '%s\n' "$*" >&2; exit 1; }
check(){
    for cmd in niri qs kitty python3 git; do command -v "$cmd" >/dev/null || fail "Missing package for $cmd"; done
    niri validate -c "$root/.config/niri/config.kdl"
}
if [[ ${1:-} == --check ]]; then check; exit; fi
[[ $EUID != 0 ]] || fail 'Run from your regular account without sudo.'
if [[ ${1:-} == --status ]]; then
    dir="$dest/.local/share/alucard-os"
    if ! sudo -Hu "$account" -- test -d "$dir/.git"; then
        echo 'Dedicated Alucard OS checkout not found.'
        exit 1
    fi
    sudo -Hu "$account" -- git -C "$dir" log -1 --format='%h %s'
    grep '^Name=' /usr/share/wayland-sessions/alucard.desktop
    exit
fi
check
[[ $(id -un) != "$account" ]] || fail 'Use your regular admin account to register the session.'
[[ ${1:-} == --create || ${1:-} == --session || $# == 0 ]] || fail 'Use --create, --session or --check.'
cd /
as_user(){ sudo -Hu "$account" -- /usr/bin/env -i HOME="$dest" USER="$account" PATH=/usr/bin:/bin LANG=C.UTF-8 "$@"; }
if ! getent passwd "$account" >/dev/null; then
    [[ ${1:-} == --create && ! -e "$dest" && ! -L "$dest" ]] || fail 'No dedicated account. Use --create.'
    read -rp 'Create alykard? Type CREATE to continue: ' answer
    [[ $answer == CREATE ]] || exit 1
    sudo useradd -m -U -s /bin/bash "$account"
    as_user touch "$dest/.alucard-profile"
    sudo passwd "$account"
fi
[[ $(getent passwd "$account" | cut -d: -f6) == "$dest" && ! -L "$dest" ]] || fail 'Unexpected home.'
as_user test -f "$dest/.alucard-profile" || as_user test -f "$dest/.nocturne-profile" || fail 'Unrecognized account.'
dir="$dest/.local/share/alucard-os"
if ! as_user test -d "$dir/.git"; then
    as_user git clone --single-branch --depth 1 -b alucard-os "$repo" "$dir"
else
    [[ $(as_user git -C "$dir" remote get-url origin) == "$repo" ]] || fail 'Unexpected session repository.'
    as_user bash "$dir/bin/alucard" update
fi
as_user bash -c 'cd "$HOME/.local/share/alucard-os" && bash install.sh --check'
as_user mkdir -p "$dest/.config/alucard"
as_user touch "$dest/.alucard-profile"
# Запускать пользовательский код разрешено только владельцу этого профиля.
for path in /usr/local/bin/alucard-session /usr/share/wayland-sessions/alucard.desktop; do
    [[ ! -L $path && ( ! -e $path || -f $path ) ]] || fail "Unexpected path $path"
    if [[ -e $path ]]; then grep -Fxq '# Alucard OS session' "$path" || fail "Already used: $path"; fi
done
sudo install -Dm755 "$root/session/launch" /usr/local/bin/alucard-session
sudo install -Dm644 "$root/session/alucard.desktop" /usr/share/wayland-sessions/alucard.desktop
echo 'Choose alykard and Niri (Alucard OS) at login.'
