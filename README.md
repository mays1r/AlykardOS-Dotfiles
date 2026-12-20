# ✦ AlykardOS · Nocturne 0.2

**mays1r** · CachyOS / Niri / Quickshell · RU + EN

Минималистичная панель в цветах тёмной стали, вина и слоновой кости. Вдохновение — Hellsing, Claymore и Berserk. Архитектурный ориентир — [AngelOS](https://github.com/MixaDoDs/AngelOS-Dotfiles). Код и оформление написаны отдельно для AlykardOS.

## Старт / Quick start

```bash
git clone https://github.com/mays1r/AlykardOS-Dotfiles.git
cd AlykardOS-Dotfiles
bash install.sh
```

Запускай от своего пользователя. В меню выбери язык, при необходимости установи зависимости (5), проверь конфиг (1), запусти предпросмотр (2). Каждый пункт выполняется отдельным запуском. Ctrl+C закрывает предпросмотр. Для установки выбери 3, затем запусти `qs -c alykard`.

Run as your normal user. Choose English, then dependencies (5), check (1), preview (2) or install (3). Run the menu again for each action. Stop preview with Ctrl+C. Start the installed panel with `qs -c alykard`.

| Command | Действие / Action |
|---|---|
| bash install.sh --deps | Установка пакетов через pacman / Install dependencies |
| bash install.sh --check | Проверка зависимостей и примера Niri / Check dependencies and sample config |
| bash install.sh --preview | Предпросмотр из репозитория / Preview from checkout |
| bash install.sh --panel | Установить только панель / Install panel only |
| bash install.sh --update | Сохранить копию и обновить из текущей папки / Back up and replace from checkout |
| bash install.sh --restore snapshot.XXXXXXXX | Вернуть копию по имени из журнала установки / Restore by printed backup name |

## Управление / Controls

✦ открывает Fuzzel. RU/EN меняет язык панели независимо от установщика. Стрелка перемещает панель по кругу сверху → справа → снизу → слева. Выбор общий для всех экранов и хранится в ~/.config/alykard-panel.ini.

✦ opens Fuzzel. RU/EN switches the panel language independently of the installer. The arrow cycles clockwise through all four edges. Settings persist across restarts and apply to all screens.

## Niri

Текущие настройки Niri не меняются. Для автозапуска добавь один раз в свой config.kdl после проверки панели / Optional autostart in your existing config.kdl:

```kdl
spawn-at-startup "qs" "-c" "alykard"
```

Если уже запущена другая панель, обе будут видны. В .config/niri лежит отдельный пример с Mod+Return (Kitty), Mod+D (Fuzzel) и Mod+Tab (обзор). В нём нет автоблокировки. Сохрани свои настройки экранов и клавиатуры.

The bundled Niri sample has no automatic locking. Keep your existing monitor, input and lock settings. Other panels remain running.

## Обновление / Update

```bash
git pull --ff-only
bash install.sh --update
```

Перезапусти панель. Копии хранятся в ~/.local/state/alykard. Для удаления останови панель, убери строку автозапуска и перемести ~/.config/quickshell/alykard в резервное место. Пути учитывают XDG_CONFIG_HOME и XDG_STATE_HOME.

Restart the panel. Backups live in ~/.local/state/alykard. To uninstall, stop the panel, remove its autostart entry and move ~/.config/quickshell/alykard out of the config directory.

## Tests

```bash
bash scripts/check.sh
python scripts/test_panel.py  # PySide6-Essentials
```

Qt tests cover the panel component. Live Quickshell and Niri testing is still pending.
