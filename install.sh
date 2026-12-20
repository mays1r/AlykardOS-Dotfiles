#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
base=${XDG_CONFIG_HOME:-$HOME/.config}
dst="$base/quickshell/alykard"
src=.config/quickshell/alykard
state="${XDG_STATE_HOME:-$HOME/.local/state}/alykard"
lang=${ALYKARD_LANG:-${LANG:-ru}}
say() { if [[ $lang == ru* ]]; then echo "$1"; else echo "$2"; fi; }
check() {
  local app
  for app in niri qs fuzzel kitty; do
    command -v "$app" >/dev/null || { say "Не найден $app" "Missing $app"; return 1; }
  done
  niri validate -c "$PWD/.config/niri/config.kdl"
}
deploy() {
  mkdir -p "$(dirname "$dst")" "$state"
  if [[ -L $dst || ( -e $dst && ! -d $dst ) ]]; then
    say "Проверь путь $dst" "Check path $dst"; return 1
  fi
  stage=$(mktemp -d "$(dirname "$dst")/.alykard.XXXXXXXX")
  trap 'rm -rf -- "$stage"' EXIT
  cp -R "$1/." "$stage/"
  if [[ -d $dst ]]; then
    backup=$(mktemp -d "$state/snapshot.XXXXXXXX")
    cp -a "$dst/." "$backup/"
    echo "Backup → $backup"
    mv -T "$dst" "$stage.old"
  fi
  if ! mv -T "$stage" "$dst"; then
    if [[ -d $stage.old ]]; then mv -T "$stage.old" "$dst"; fi
    return 1
  fi
  if [[ -d $stage.old ]]; then rm -rf -- "$stage.old"; fi
  echo "✦ AlykardOS · qs -c alykard"
}
mode=${1:-}
if [[ -z $mode ]]; then
  echo "✦ AlykardOS   /   Nocturne   ·   mays1r"
  read -rp '1 Русский   2 English  > ' choice
  case $choice in 1) lang=ru;; 2) lang=en;; *) exit 1;; esac
  say '1 Проверить   2 Примерить   3 Установить   4 Обновить   5 Зависимости   0 Выход' '1 Check   2 Preview   3 Install   4 Update   5 Dependencies   0 Exit'
  read -rp '> ' choice
  case $choice in 1) mode=--check;; 2) mode=--preview;; 3) mode=--panel;; 4) mode=--update;; 5) mode=--deps;; 0) exit;; *) exit 1;; esac
fi
case $mode in
  --check) check ;;
  --preview) exec qs -p "$PWD/$src/shell.qml" ;;
  --deps) mapfile -t packages < packages/pacman.txt; sudo pacman -S --needed "${packages[@]}" ;;
  --panel)
    if [[ -e $dst || -L $dst ]]; then say 'Профиль существует. Для обновления выбери --update.' 'Profile exists. Use --update.'; exit 1; fi
    deploy "$src" ;;
  --update)
    [[ -f $dst/shell.qml ]] || exit 1
    deploy "$src" ;;
  --restore)
    [[ ${2:-} =~ ^snapshot\.[a-zA-Z0-9]+$ && -f $state/$2/shell.qml ]] || { echo '--restore snapshot.XXXXXXXX'; exit 1; }
    deploy "$state/$2" ;;
  *) echo '--check --preview --deps --panel --update --restore snapshot.XXXXXXXX'; exit 1;;
esac
