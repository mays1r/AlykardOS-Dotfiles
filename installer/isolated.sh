# Sourced before any writes or automatic updates.
account=alykard
dest=/home/alykard
repo=https://github.com/mays1r/AlykardOS-Dotfiles.git
stop() { printf '%s\n' "$*" >&2; exit 1; }
audit() {
  local state="${XDG_STATE_HOME:-$HOME/.local/state}/angelos" log
  printf 'Read-only inspection of %s. No automatic restore.\n' "$HOME"
  for log in "$state"/install-*.log; do
    [[ -f "$log" ]] || continue
    echo "$log"
    grep -E '── |Installing configuration|Установка конфиг|Files:|Файлы:|ERROR|ОШИБКА' "$log" | tail -6 || :
  done
  find "$HOME/.config" "$HOME/.local/bin" -maxdepth 3 -name '*.bak.*' -print 2>/dev/null | tail -20 || :
  if [[ -f "$HOME/.config/angelos/dotfiles-source" ]]; then
    grep '^repo=' "$HOME/.config/angelos/dotfiles-source" || :
  fi
  if command -v niri >/dev/null && [[ -f "$HOME/.config/niri/config.kdl" ]]; then
    niri validate -c "$HOME/.config/niri/config.kdl"
  fi
}
isolated_home() {
  [[ $(id -un) == "$account" && "$EUID" != 0 && "$HOME" == "$dest" &&
     $(getent passwd "$account" | cut -d: -f6) == "$dest" &&
     -O "$dest" && ! -L "$dest" && -f "$dest/.nocturne-profile" ]] ||
    stop 'Refusing to install into this account. Use ./install.sh --create from your normal login.'
  local dir
  for dir in .config .local .local/bin .local/share .config/niri .config/angelos .config/quickshell; do
    [[ ! -L "$dest/$dir" ]] || stop "Linked profile path: $dir"
  done
}
as_profile() {
  sudo -H -u "$account" -- /usr/bin/env -i HOME="$dest" USER="$account" LOGNAME="$account" LANG=C.UTF-8 PATH=/usr/bin:/bin "$@"
}
install_session() {
  local launcher=/usr/local/bin/alykard-niri-session
  local entry=/usr/share/wayland-sessions/niri-alykardos.desktop
  [[ -x /usr/bin/niri ]] || stop 'System Niri is missing.'
  as_profile /usr/bin/test -x "$dest/.local/bin/alykard" || stop 'Missing AlykardOS launcher.'
  as_profile /usr/bin/bash -c 'cd "$HOME" && /usr/bin/niri validate -c "$HOME/.config/niri/config.kdl"'
  local file
  for file in "$launcher" "$entry"; do
    [[ ! -L "$file" && ( ! -e "$file" || -f "$file" ) ]] || stop "Unexpected session path: $file"
    if [[ -f "$file" ]] && ! grep -Fxq '# Managed by AlykardOS' "$file"; then
      if [[ "$file" == "$launcher" ]]; then
        cmp -s "$file" - <<'OLD' || stop "Unrecognized launcher: $file"
#!/bin/sh
[ "$(id -un)" = "alykard" ] || exit 1
exec /usr/bin/niri "$@"
OLD
      else
        cmp -s "$file" - <<'OLD' || stop "Unrecognized session: $file"
[Desktop Entry]
Name=Niri (AlykardOS)
Comment=AlykardOS desktop on Niri
Exec=/usr/local/bin/alykard-niri-session
Type=Application
DesktopNames=niri
OLD
      fi
    fi
  done
  sudo /usr/bin/install -D -m 0755 -o root -g root /dev/stdin "$launcher" <<'LAUNCH'
#!/bin/sh
# Managed by AlykardOS
set -eu
[ "$(/usr/bin/id -un)" = alykard ] && [ "$HOME" = /home/alykard ] && [ -f "$HOME/.nocturne-profile" ] || exit 1
cd "$HOME"
export PATH="$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin"
export XDG_CONFIG_HOME="$HOME/.config" XDG_CURRENT_DESKTOP=niri XDG_SESSION_TYPE=wayland
unset NIRI_CONFIG
mkdir -p "$HOME/.local/state/alykard"
exec >>"$HOME/.local/state/alykard/session.log" 2>&1
date -Is
if [ -x /usr/bin/niri-session ]; then
    exec /usr/bin/niri-session
fi
exec /usr/bin/niri --session
LAUNCH
  sudo /usr/bin/install -D -m 0644 -o root -g root /dev/stdin "$entry" <<'DESKTOP'
[Desktop Entry]
# Managed by AlykardOS
Name=Niri (AlykardOS)
Comment=AlykardOS Nocturne
Exec=/usr/local/bin/alykard-niri-session
Type=Application
DesktopNames=niri;
DESKTOP
  echo 'Select alykard + Niri (AlykardOS). To return, choose your original account and session.'
}
provision() {
  [[ $EUID != 0 && -t 0 ]] || stop 'Run as your normal user in a terminal.'
  cd /
  export PATH=/usr/bin:/bin
  for cmd in sudo git niri python3 useradd passwd; do
    command -v "$cmd" >/dev/null || stop "Missing: $cmd"
  done
  [[ -x /usr/bin/niri && -x /usr/bin/git ]] || stop 'System Niri and Git are required.'
  [[ -x /usr/bin/qs || -x /usr/bin/quickshell ]] || stop 'Install system Quickshell first.'
  if [[ $1 == --create ]]; then
    if getent passwd "$account" >/dev/null || getent group "$account" >/dev/null || [[ -e "$dest" || -L "$dest" ]]; then
      stop 'Account, group or home already exists. Nothing overwritten.'
    fi
    printf 'Create a separate non-admin Linux login named alykard in /home/alykard? Type CREATE: '
    read -r answer
    [[ $answer == CREATE ]] || exit 1
    sudo /usr/bin/useradd -m -U -d "$dest" -s /bin/bash "$account"
    as_profile /usr/bin/touch "$dest/.nocturne-profile"
  fi
  [[ $(getent passwd "$account" | cut -d: -f6) == "$dest" && ! -L "$dest" ]] || stop 'Unexpected home.'
  as_profile /usr/bin/test -f "$dest/.nocturne-profile" || stop 'Not a Nocturne account.'
  if [[ $1 == --session ]]; then
    install_session
    return
  fi
  local checkout="$dest/AlykardOS-Dotfiles"
  if ! as_profile /usr/bin/test -d "$checkout/.git"; then
    as_profile /usr/bin/git clone -- "$repo" "$checkout"
  fi
  if [[ $1 == --restore ]]; then
    as_profile /usr/bin/bash -euc '
      cd "$HOME/AlykardOS-Dotfiles"
      [[ $(git remote get-url origin) == "$1" && $(git branch --show-current) == main && -z $(git status --porcelain) ]] || {
        echo "Expected a clean AlykardOS-Dotfiles checkout on main. No files changed." >&2; exit 1;
      }
      git fetch origin main
      git merge --ff-only FETCH_HEAD
      ./install.sh --check
      if [[ -f .git/HEAD && -f "$HOME/.config/angelos/settings.json" ]]; then
        backup=$(mktemp -d "$HOME/nocturne-backup.XXXXXXXX")
        cp -p "$HOME/.config/angelos/settings.json" "$backup/settings.json"
        echo "Saved preferences in $backup"
      fi
      ./install.sh
    ' bash "$repo"
    install_session
    return
  fi
  as_profile /usr/bin/bash -c 'cd "$HOME/AlykardOS-Dotfiles" && ./install.sh --check && ./install.sh'
  echo "Set the password for the separate alykard login (also resets it on --resume)."
  sudo /usr/bin/passwd "$account"
  install_session
}
case "${1:-}" in
  --audit) audit; exit 0 ;;
  --create|--resume|--session|--restore) provision "$1"; exit 0 ;;
  --help|-h) echo 'Original login: --audit | --check | --create | --resume | --session | --restore. Dedicated alykard login: ./install.sh'; exit 0 ;;
  "") isolated_home ;;
  *) stop 'Unknown option. Use --help.' ;;
esac
# Drop inherited overrides, including desktop bus paths, package choices and XDG locations.
if [[ ${NOCTURNE_CLEAN:-} != 1 ]]; then
  exec /usr/bin/env -i HOME="$dest" USER="$account" LOGNAME="$account" LANG=C.UTF-8 PATH=/usr/bin:/bin NOCTURNE_CLEAN=1 /usr/bin/bash "$ROOT/install.sh"
fi
export XDG_CONFIG_HOME="$dest/.config" XDG_DATA_HOME="$dest/.local/share" XDG_STATE_HOME="$dest/.local/state" XDG_CACHE_HOME="$dest/.cache"
export SKIP_PACKAGES=1 FOLLOW_SYSTEM=0 ENABLE_SERVICES=0 INTERACTIVE=0 ANGELOS_SELF_UPDATE=0 ANGELOS_RESTART=shell
export CACHYOS_REPOS=0 INSTALL_WALLPAPERS=0 INSTALL_VOXTYPE=0 DOWNLOAD_VOXTYPE_MODEL=0 INSTALL_TOOLS=0 INSTALL_APPS=0
export INSTALL_SDDM=0 FISH_DEFAULT=0 DEVICE_ACCESS=0 SMOOTH_MEMORY=0 MINIMIZE_HOOK=0 ANGEL_NIRI=0 INTRO_SOUNDS=0
